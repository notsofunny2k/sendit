fn main() {
    // VERSIONINFO metadata for the Windows exe, mirroring app/windows/runner/Runner.rc.
    // Code signing expects ProductName/ProductVersion on all signed binaries.
    if std::env::var_os("CARGO_CFG_WINDOWS").is_some() {
        let mut res = winresource::WindowsResource::new();
        res.set("ProductName", "Sendit");
        res.set("FileDescription", "Sendit CLI");
        res.set("CompanyName", "Sendit");
        res.set("OriginalFilename", "sendit.exe");
        res.set("InternalName", "sendit");
        res.set("LegalCopyright", "Based on LocalSend, Copyright (C) 2022-2026 Tien Nam Do");
        // FileVersion/ProductVersion are derived from CARGO_PKG_VERSION automatically.
        res.compile().expect("failed to compile Windows resources");
    }
}
