//! Native form of the wrapper: rosetta_check_native <export.ndjson>
//! The check runs on a thread with a 32 MiB stack (nanoda's own default for its workers).
fn main() {
    let path = std::env::args().nth(1).expect("usage: rosetta_check_native <export.ndjson>");
    let bytes = std::fs::read(&path).expect("cannot read the export");
    rosetta_check::install_hook();
    let default_hook_note = "check failed";
    let t = std::time::Instant::now();
    let h = std::thread::Builder::new().stack_size(32 << 20).spawn(move || rosetta_check::check_export(&bytes)).unwrap();
    match h.join() {
        Ok(s) => { println!("{}", s); println!("check ms: {}", t.elapsed().as_millis()); if !s.starts_with("{\"ok\":true") { std::process::exit(2) } }
        Err(_) => { println!("{}", rosetta_check::result()); eprintln!("{}", default_hook_note); std::process::exit(101) }
    }
}
