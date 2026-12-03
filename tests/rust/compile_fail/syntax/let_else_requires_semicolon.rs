// expect: expected `;`
fn start(value: Option<u8>) { let Some(_) = value else { return; } }
