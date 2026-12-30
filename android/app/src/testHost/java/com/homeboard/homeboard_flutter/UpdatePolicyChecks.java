package com.homeboard.homeboard_flutter;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

public final class UpdatePolicyChecks {
    interface Action { void run(); }
    static void rejects(Action action) {
        try { action.run(); } catch (IllegalArgumentException expected) { return; }
        throw new AssertionError("Unsafe input accepted");
    }
    static Set<String> set(String... values) { return new HashSet<>(Arrays.asList(values)); }
    public static void main(String[] args) {
        assert UpdatePolicy.repository("https://github.com/example/homeboard.git").equals("example/homeboard");
        assert UpdatePolicy.repository(" example/homeboard ").equals("example/homeboard");
        for (String bad : new String[]{"../repo", "example/..", "example/repo/extra", "https://evil.test/example/repo", "https://github.com/example/repo?token=x", "-bad/repo", "example/repo#fragment"}) {
            rejects(() -> UpdatePolicy.repository(bad));
        }
        assert UpdatePolicy.version("v0.1.15").equals("0.1.15");
        assert UpdatePolicy.newer("0.10.0", "0.9.99");
        assert !UpdatePolicy.newer("0.1.15", "0.1.15");
        assert !UpdatePolicy.newer("0.1.14", "0.1.15");
        for (String bad : new String[]{"v01.1.1", "v1.2.3-beta", "../../x", "v999999999999.0.0"}) rejects(() -> UpdatePolicy.version(bad));
        String download = "https://github.com/example/homeboard/releases/download/v0.1.15/HomeBoard-Next-0.1.15-armv7.apk";
        UpdatePolicy.download(download, "example/homeboard", "0.1.15");
        UpdatePolicy.download(download.replace("example/homeboard", "Example/HomeBoard"), "example/homeboard", "0.1.15");
        rejects(() -> UpdatePolicy.download(download.replace("example/homeboard", "attacker/homeboard"), "example/homeboard", "0.1.15"));
        rejects(() -> UpdatePolicy.download(download + "?redirect=1", "example/homeboard", "0.1.15"));
        UpdatePolicy.redirect("https://release-assets.githubusercontent.com/path?signature=opaque");
        UpdatePolicy.redirect("https://objects.githubusercontent.com/path");
        for (String bad : new String[]{"http://github.com/file", "https://github.com.evil.test/file", "https://github.com@evil.test/file", "https://127.0.0.1/file", "https://github.com:444/file", "file:///data/data/app/key"}) rejects(() -> UpdatePolicy.redirect(bad));
        assert UpdatePolicy.digest("sha256:" + "a".repeat(64)).equals("a".repeat(64));
        rejects(() -> UpdatePolicy.digest("sha256:abc"));
        rejects(() -> UpdatePolicy.digest("md5:" + "a".repeat(64)));
        Set<String> libs = set("lib/armeabi-v7a/libapp.so", "lib/armeabi-v7a/libflutter.so");
        UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.15", 18, 29, set("signer"), libs, "0.1.15", 17, 29, set("signer"));
        rejects(() -> UpdatePolicy.archive("com.other.app", "0.1.15", 18, 29, set("signer"), libs, "0.1.15", 17, 29, set("signer")));
        rejects(() -> UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.15", 17, 29, set("signer"), libs, "0.1.15", 17, 29, set("signer")));
        rejects(() -> UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.15", 18, 29, set("attacker"), libs, "0.1.15", 17, 29, set("signer")));
        rejects(() -> UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.15", 18, 30, set("signer"), libs, "0.1.15", 17, 29, set("signer")));
        rejects(() -> UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.14", 18, 29, set("signer"), libs, "0.1.15", 17, 29, set("signer")));
        libs.add("lib/arm64-v8a/libapp.so");
        rejects(() -> UpdatePolicy.archive("com.homeboard.homeboard_flutter", "0.1.15", 18, 29, set("signer"), libs, "0.1.15", 17, 29, set("signer")));
        System.out.println("Update URL, version, package, signing-identity, ABI and downgrade guards passed.");
        BackupPolicy.entries(Arrays.asList("board.json", "manifest.json", "photos/0.img"), set("board.json", "photos/0.img"), Arrays.asList("photos/0.img"));
        BackupPolicy.entries(Arrays.asList("board.json", "manifest.json"), set("board.json"), Arrays.asList());
        rejects(() -> BackupPolicy.entries(Arrays.asList("board.json", "manifest.json", "../key"), set("board.json", "../key"), Arrays.asList()));
        rejects(() -> BackupPolicy.entries(Arrays.asList("board.json", "board.json", "manifest.json"), set("board.json"), Arrays.asList()));
        rejects(() -> BackupPolicy.entries(Arrays.asList("board.json", "manifest.json", "photos/../../key"), set("board.json", "photos/../../key"), Arrays.asList("photos/../../key")));
        rejects(() -> BackupPolicy.entries(Arrays.asList("board.json", "manifest.json", "photos/1.img"), set("board.json", "photos/1.img"), Arrays.asList("photos/1.img")));
        rejects(() -> BackupPolicy.entries(Arrays.asList("board.json", "manifest.json"), set("board.json", "api-key.json"), Arrays.asList()));
        System.out.println("Backup traversal, duplicates, missing entries and extra-file guards passed.");
    }
}
