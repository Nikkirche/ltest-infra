use std::{env, path::PathBuf, process::Command};

fn main() {
    let out = PathBuf::from(env::var_os("OUT_DIR").unwrap());
    assert!(Command::new("clang-19")
        .args(["-c", "stack_attributes.c", "-o"])
        .arg(out.join("stack_attributes.o"))
        .status()
        .unwrap()
        .success());
    assert!(Command::new("llvm-ar-19")
        .arg("rcs")
        .arg(out.join("libstack_attributes.a"))
        .arg(out.join("stack_attributes.o"))
        .status()
        .unwrap()
        .success());
    println!("cargo:rustc-link-search=native={}", out.display());
    println!("cargo:rustc-link-lib=static=stack_attributes");
    println!("cargo:rerun-if-changed=stack_attributes.c");
}
