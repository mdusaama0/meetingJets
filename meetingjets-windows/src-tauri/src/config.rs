use std::collections::HashMap;

pub const CLIENT_ID: &str = "346197686410-1kdbiaejj4i04p9qbrpb2jkekvt0fpcp.apps.googleusercontent.com";
pub const CLIENT_SECRET: &str = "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";

pub const SCOPES: &str =
    "https://www.googleapis.com/auth/calendar.readonly \
     https://www.googleapis.com/auth/userinfo.email";

pub fn redirect_uri(port: u16) -> String {
    format!("http://127.0.0.1:{}/oauth2callback", port)
}

/// Parses a .env file string into a key-value map.
pub fn parse_env(contents: &str) -> HashMap<String, String> {
    let mut map = HashMap::new();
    for line in contents.lines() {
        let trimmed = line.trim();
        if trimmed.is_empty() || trimmed.starts_with('#') {
            continue;
        }
        if let Some((key, value)) = trimmed.split_once('=') {
            map.insert(key.trim().to_string(), value.trim().to_string());
        }
    }
    map
}
