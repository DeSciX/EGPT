//! Wrapper over `nanoda_lib` (used unchanged). It parses an export from a byte slice, checks every
//! declaration in file order on the calling thread (`ExportFile::check_declar`, the same entry
//! `check_all_declars_serial` uses), and remembers the declaration in hand so a failure can name it.
//! `nanoda_lib` reports a failed check by panicking; the panic hook records the message.
use nanoda_lib::env::Declar;
use nanoda_lib::util::Config;
use std::sync::Mutex;

static CURRENT: Mutex<String> = Mutex::new(String::new());
static RESULT: Mutex<String> = Mutex::new(String::new());
static DONE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

const CONFIG: &str = r#"{
  "use_stdin": true,
  "num_threads": 1,
  "permitted_axioms": ["propext", "Quot.sound"],
  "unpermitted_axiom_hard_error": true,
  "nat_extension": true,
  "string_extension": true,
  "print_axioms": false,
  "print_success_message": false
}"#;

fn esc(s: &str) -> String { serde_json::to_string(s).unwrap() }

/// Installs the hook that turns a panic into a JSON result naming the declaration in hand.
pub fn install_hook() {
    std::panic::set_hook(Box::new(|info| {
        let cur = CURRENT.try_lock().map(|g| g.clone()).unwrap_or_default();
        let done = DONE.load(std::sync::atomic::Ordering::Relaxed);
        let msg = format!(
            "{{\"ok\":false,\"stage\":\"check\",\"checked_before_failure\":{},\"declaration\":{},\"message\":{}}}",
            done, esc(&cur), esc(&info.to_string())
        );
        #[cfg(not(target_arch = "wasm32"))]
        eprintln!("{}", msg);
        if let Ok(mut r) = RESULT.try_lock() { *r = msg; }
    }));
}

pub fn result() -> String { RESULT.lock().unwrap().clone() }

/// Returns a JSON object as a string. On a failed check the library panics and this does not return.
pub fn check_export(bytes: &[u8]) -> String {
    let cfg: Config = serde_json::from_str(CONFIG).unwrap();
    *CURRENT.lock().unwrap() = String::from("(parsing the export)");
    let (export_file, skipped) = match nanoda_lib::parser::parse_export_file(bytes, cfg) {
        Ok(x) => x,
        Err(e) => {
            let s = format!("{{\"ok\":false,\"stage\":\"parse\",\"message\":{}}}", esc(&e.to_string()));
            *RESULT.lock().unwrap() = s.clone();
            return s
        }
    };
    let mut axioms: Vec<String> = Vec::new();
    for declar in export_file.declars.values() {
        let name = export_file.with_ctx(|ctx| format!("{:?}", ctx.debug_print(declar.info().name)));
        if let Declar::Axiom { .. } = declar { axioms.push(name.clone()); }
        *CURRENT.lock().unwrap() = name;
        export_file.check_declar(declar);
        DONE.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    }
    let s = format!(
        "{{\"ok\":true,\"checked\":{},\"axioms_admitted\":[{}],\"axioms_skipped\":[{}]}}",
        export_file.declars.len(),
        axioms.iter().map(|a| esc(a)).collect::<Vec<_>>().join(","),
        skipped.iter().map(|a| esc(a)).collect::<Vec<_>>().join(",")
    );
    *RESULT.lock().unwrap() = s.clone();
    s
}

// ---- the wasm ABI: alloc / check / result_ptr / result_len --------------------------------
#[no_mangle]
pub extern "C" fn rc_alloc(len: usize) -> *mut u8 {
    let mut v = Vec::<u8>::with_capacity(len);
    let p = v.as_mut_ptr();
    std::mem::forget(v);
    p
}

/// Check the export at `ptr..ptr+len`. Returns 1 if every declaration checked, 0 on a parse
/// error. A failed check traps (panic = abort); the result text is still readable afterwards.
#[no_mangle]
pub extern "C" fn rc_check(ptr: *const u8, len: usize) -> u32 {
    install_hook();
    let bytes = unsafe { std::slice::from_raw_parts(ptr, len) };
    let s = check_export(bytes);
    if s.starts_with("{\"ok\":true") { 1 } else { 0 }
}

#[no_mangle]
pub extern "C" fn rc_result_ptr() -> *const u8 {
    // try_lock: after a trap inside a panic the lock is free (the hook released it).
    match RESULT.try_lock() { Ok(g) => g.as_ptr(), Err(_) => std::ptr::null() }
}

#[no_mangle]
pub extern "C" fn rc_result_len() -> usize {
    match RESULT.try_lock() { Ok(g) => g.len(), Err(_) => 0 }
}
