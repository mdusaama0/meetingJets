use anyhow::Result;
use keyring::Entry;

const SERVICE: &str = "com.stacktreelabs.meetingjets";

pub fn save_credential(key: &str, value: &str) -> Result<()> {
    let entry = Entry::new(SERVICE, key)?;
    entry.set_password(value)?;
    Ok(())
}

pub fn load_credential(key: &str) -> Option<String> {
    let entry = Entry::new(SERVICE, key).ok()?;
    entry.get_password().ok()
}

pub fn delete_credential(key: &str) -> Result<()> {
    let entry = Entry::new(SERVICE, key)?;
    entry.delete_password()?;
    Ok(())
}
