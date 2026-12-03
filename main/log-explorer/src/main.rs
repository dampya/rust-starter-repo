use std::env;
use std::fs::File;
use std::io::{self, BufRead, BufReader};
use std::process;

fn main() {
    let path = match env::args().nth(1) {
        Some(p) => p,
        None => {
            eprintln!("usage: log-explorer <logfile>");
            process::exit(2);
        }
    };

    if let Err(e) = run(&path) {
        eprintln!("error: {path}: {e}");
        process::exit(1);
    }
}

fn run(path: &str) -> io::Result<()> {
    let file = File::open(path)?; // syscall: openat
    let reader = BufReader::new(file);

    for (i, line) in reader.lines().enumerate() {
        let line = line?;
        println!("{:>5}  {}", i + 1, line);
    }
    Ok(())
}
