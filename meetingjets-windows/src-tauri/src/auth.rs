use crate::config::{self, CLIENT_ID, CLIENT_SECRET, SCOPES};
use crate::credentials;
use anyhow::{anyhow, Result};
use serde::{Deserialize, Serialize};
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};
use tiny_http::{Response, Server};
use url::Url;

const REFRESH_TOKEN_KEY: &str = "refreshToken";
const USER_EMAIL_KEY: &str = "googleUserEmail";

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
#[serde(tag = "type", content = "data")]
pub enum AuthState {
    Unknown,
    SignedOut,
    SigningIn,
    SignedIn { email: String },
    Error { message: String },
}

#[derive(Default)]
pub struct AuthServiceState {
    pub auth_state: AuthState,
    pub access_token: Option<String>,
    pub token_expiry: Option<Instant>,
}

impl Default for AuthState {
    fn default() -> Self {
        AuthState::Unknown
    }
}

pub type SharedAuthState = Arc<Mutex<AuthServiceState>>;

#[derive(Deserialize)]
struct TokenResponse {
    access_token: Option<String>,
    refresh_token: Option<String>,
    expires_in: Option<u64>,
}

#[derive(Deserialize)]
struct UserInfoResponse {
    email: Option<String>,
}

pub async fn check_initial_auth(state: SharedAuthState) -> AuthState {
    {
        let mut s = state.lock().unwrap();
        s.auth_state = AuthState::SigningIn;
    }

    if let Some(refresh_token) = credentials::load_credential(REFRESH_TOKEN_KEY) {
        match refresh_access_token(state.clone(), &refresh_token).await {
            Ok(_) => {
                let email = credentials::load_credential(USER_EMAIL_KEY)
                    .unwrap_or_else(|| "Google Account".to_string());
                let new_state = AuthState::SignedIn { email };
                state.lock().unwrap().auth_state = new_state.clone();
                new_state
            }
            Err(_) => {
                clear_auth_data(state.clone());
                AuthState::SignedOut
            }
        }
    } else {
        let mut s = state.lock().unwrap();
        s.auth_state = AuthState::SignedOut;
        AuthState::SignedOut
    }
}

pub async fn sign_in(state: SharedAuthState) -> Result<AuthState> {
    let port = find_available_port().ok_or_else(|| anyhow!("No available port"))?;
    let redirect_uri = config::redirect_uri(port);

    let mut url = Url::parse("https://accounts.google.com/o/oauth2/v2/auth")?;
    url.query_pairs_mut()
        .append_pair("client_id", CLIENT_ID)
        .append_pair("redirect_uri", &redirect_uri)
        .append_pair("response_type", "code")
        .append_pair("scope", SCOPES)
        .append_pair("access_type", "offline")
        .append_pair("prompt", "consent");

    open::that(url.as_str())?;

    let code = wait_for_oauth_callback(port).await?;
    exchange_code(state.clone(), &code, &redirect_uri).await?;

    let email = fetch_user_email(state.clone()).await.unwrap_or_else(|_| "Google Account".to_string());
    if let Ok(()) = credentials::save_credential(USER_EMAIL_KEY, &email) {}

    let new_state = AuthState::SignedIn { email: email.clone() };
    state.lock().unwrap().auth_state = new_state.clone();
    Ok(new_state)
}

pub async fn sign_out(state: SharedAuthState) -> AuthState {
    // Extract token in its own block so the MutexGuard is dropped before .await.
    // MutexGuard is not Send, so it cannot be held across an await point.
    let token = { state.lock().unwrap().access_token.clone() };
    if let Some(token) = token {
        let client = reqwest::Client::new();
        let _ = client
            .get(format!("https://accounts.google.com/o/oauth2/revoke?token={}", token))
            .send()
            .await;
    }
    clear_auth_data(state.clone());
    AuthState::SignedOut
}

pub async fn get_valid_access_token(state: SharedAuthState) -> Result<String> {
    // Check if current token is valid (expires in > 60 s)
    {
        let s = state.lock().unwrap();
        if let (Some(token), Some(expiry)) = (&s.access_token, s.token_expiry) {
            if expiry > Instant::now() + Duration::from_secs(60) {
                return Ok(token.clone());
            }
        }
    }

    // Refresh
    let refresh_token = credentials::load_credential(REFRESH_TOKEN_KEY)
        .ok_or_else(|| anyhow!("Not authenticated"))?;
    refresh_access_token(state.clone(), &refresh_token).await?;

    let s = state.lock().unwrap();
    s.access_token.clone().ok_or_else(|| anyhow!("No access token after refresh"))
}

// ─── Private helpers ──────────────────────────────────────────────────────────

fn clear_auth_data(state: SharedAuthState) {
    let mut s = state.lock().unwrap();
    s.access_token = None;
    s.token_expiry = None;
    s.auth_state = AuthState::SignedOut;
    let _ = credentials::delete_credential(REFRESH_TOKEN_KEY);
    let _ = credentials::delete_credential(USER_EMAIL_KEY);
}

async fn exchange_code(state: SharedAuthState, code: &str, redirect_uri: &str) -> Result<()> {
    let client = reqwest::Client::new();
    let params = [
        ("code", code),
        ("client_id", CLIENT_ID),
        ("client_secret", CLIENT_SECRET),
        ("redirect_uri", redirect_uri),
        ("grant_type", "authorization_code"),
    ];

    let resp: TokenResponse = client
        .post("https://oauth2.googleapis.com/token")
        .form(&params)
        .send()
        .await?
        .json()
        .await?;

    let access = resp.access_token.ok_or_else(|| anyhow!("No access token"))?;
    let expires_in = resp.expires_in.unwrap_or(3600);

    if let Some(refresh) = resp.refresh_token {
        credentials::save_credential(REFRESH_TOKEN_KEY, &refresh)?;
    }

    let mut s = state.lock().unwrap();
    s.access_token = Some(access);
    s.token_expiry = Some(Instant::now() + Duration::from_secs(expires_in));
    Ok(())
}

pub async fn refresh_access_token(state: SharedAuthState, refresh_token: &str) -> Result<()> {
    let client = reqwest::Client::new();
    let params = [
        ("refresh_token", refresh_token),
        ("client_id", CLIENT_ID),
        ("client_secret", CLIENT_SECRET),
        ("grant_type", "refresh_token"),
    ];

    let response = client
        .post("https://oauth2.googleapis.com/token")
        .form(&params)
        .send()
        .await?;

    if response.status().is_client_error() {
        clear_auth_data(state);
        return Err(anyhow!("Refresh failed: session expired"));
    }

    let resp: TokenResponse = response.json().await?;
    let access = resp.access_token.ok_or_else(|| anyhow!("No access token in refresh"))?;
    let expires_in = resp.expires_in.unwrap_or(3600);

    if let Some(refresh) = resp.refresh_token {
        let _ = credentials::save_credential(REFRESH_TOKEN_KEY, &refresh);
    }

    let mut s = state.lock().unwrap();
    s.access_token = Some(access);
    s.token_expiry = Some(Instant::now() + Duration::from_secs(expires_in));
    Ok(())
}

async fn fetch_user_email(state: SharedAuthState) -> Result<String> {
    let token = get_valid_access_token(state).await?;
    let client = reqwest::Client::new();
    let resp: UserInfoResponse = client
        .get("https://www.googleapis.com/oauth2/v1/userinfo?alt=json")
        .bearer_auth(&token)
        .send()
        .await?
        .json()
        .await?;
    resp.email.ok_or_else(|| anyhow!("No email in response"))
}

async fn wait_for_oauth_callback(port: u16) -> Result<String> {
    let addr = format!("127.0.0.1:{}", port);
    let server = Server::http(&addr).map_err(|e| anyhow!("Cannot bind to {}: {}", addr, e))?;

    // 5-minute timeout
    let deadline = std::time::SystemTime::now() + Duration::from_secs(300);

    loop {
        if std::time::SystemTime::now() > deadline {
            return Err(anyhow!("OAuth callback timed out"));
        }

        if let Some(request) = server.recv_timeout(Duration::from_secs(1))? {
            let url_str = format!("http://127.0.0.1{}", request.url());
            if let Ok(url) = Url::parse(&url_str) {
                if let Some(code) = url.query_pairs().find(|(k, _)| k == "code").map(|(_, v)| v.into_owned()) {
                    let html = "<html><head><meta charset='utf-8'><title>MeetingJets</title></head>\
                        <body style='font-family:-apple-system,sans-serif;text-align:center;padding:60px;background:#0a0e27;color:#4ECDC4'>\
                        <h2>&#x2705; Signed in to MeetingJets!</h2><p style='color:#888'>You can close this tab.</p></body></html>";
                    let response = Response::from_string(html)
                        .with_header(tiny_http::Header::from_bytes("Content-Type", "text/html").unwrap());
                    let _ = request.respond(response);
                    return Ok(code);
                }
            }
            let response = Response::from_string("Waiting for auth...");
            let _ = request.respond(response);
        }
    }
}

fn find_available_port() -> Option<u16> {
    for port in 52000..=52100 {
        if std::net::TcpListener::bind(("127.0.0.1", port)).is_ok() {
            return Some(port);
        }
    }
    None
}
