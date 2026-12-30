package com.homeboard.homeboard_flutter;

import java.net.URI;
import java.util.Set;

/** Pure policy shared by the Android updater and host safety regressions. */
public final class UpdatePolicy {
    private UpdatePolicy() {}
    private static void need(boolean condition, String message) {
        if (!condition) throw new IllegalArgumentException(message);
    }
    public static String repository(String value) {
        String repo = value.trim();
        if (repo.startsWith("https://")) {
            URI uri = URI.create(repo);
            need("github.com".equals(uri.getHost()) && uri.getUserInfo() == null && uri.getPort() == -1 && uri.getQuery() == null && uri.getFragment() == null, "Enter a GitHub owner/repository or HTTPS repository URL.");
            repo = uri.getPath().replaceFirst("^/", "");
        }
        if (repo.endsWith(".git")) repo = repo.substring(0, repo.length() - 4);
        need(repo.matches("[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?/[A-Za-z0-9_.-]{1,100}"), "Enter a GitHub owner/repository.");
        String name = repo.substring(repo.indexOf('/') + 1);
        need(!name.equals(".") && !name.equals(".."), "Invalid GitHub repository.");
        return repo;
    }
    public static String version(String tag) {
        need(tag.matches("v(?:0|[1-9][0-9]{0,5})\\.(?:0|[1-9][0-9]{0,5})\\.(?:0|[1-9][0-9]{0,5})"), "Use a stable release tag such as v0.1.15.");
        return tag.substring(1);
    }
    public static boolean newer(String candidate, String current) {
        String[] a = version("v" + candidate).split("\\.");
        String[] b = version("v" + current).split("\\.");
        for (int i = 0; i < 3; i++) {
            int difference = Integer.compare(Integer.parseInt(a[i]), Integer.parseInt(b[i]));
            if (difference != 0) return difference > 0;
        }
        return false;
    }
    public static void redirect(String value) {
        URI uri = URI.create(value);
        String host = uri.getHost() == null ? "" : uri.getHost().toLowerCase(java.util.Locale.ROOT);
        need("https".equals(uri.getScheme()) && uri.getUserInfo() == null && (uri.getPort() == -1 || uri.getPort() == 443) && uri.getFragment() == null &&
            ("github.com".equals(host) || "release-assets.githubusercontent.com".equals(host) || "objects.githubusercontent.com".equals(host)), "Update download left GitHub HTTPS hosts.");
    }
    public static void download(String value, String repo, String version) {
        repository(repo); version("v" + version);
        String prefix = "https://github.com/" + repo;
        String suffix = "/releases/download/v" + version + "/HomeBoard-Next-" + version + "-armv7.apk";
        need(value.length() == prefix.length() + suffix.length() && value.regionMatches(true, 0, prefix, 0, prefix.length()) && value.substring(prefix.length()).equals(suffix), "Release asset URL does not match this repository and version.");
        redirect(value);
    }
    public static String digest(String value) {
        need(value.matches("sha256:[a-fA-F0-9]{64}"), "Release APK needs a GitHub SHA-256 digest. Upload a fresh signed APK asset.");
        return value.substring(7).toLowerCase(java.util.Locale.ROOT);
    }
    public static void archive(String packageName, String versionName, long code, int minSdk, Set<String> signers, Set<String> libraries,
                               String expectedVersion, long installedCode, int deviceSdk, Set<String> installedSigners) {
        need("com.homeboard.homeboard_flutter".equals(packageName), "This APK belongs to another app.");
        need(expectedVersion.equals(versionName), "APK version does not match its release tag.");
        need(code > installedCode, "APK is not newer than the installed build.");
        need(minSdk <= deviceSdk, "APK requires a newer Android version.");
        need(!signers.isEmpty() && signers.equals(installedSigners), "APK signing identity differs. Never uninstall to bypass this check.");
        need(libraries.contains("lib/armeabi-v7a/libapp.so") && libraries.contains("lib/armeabi-v7a/libflutter.so"), "Release APK is missing the ARM32 app libraries.");
        for (String library : libraries) need(library.startsWith("lib/armeabi-v7a/"), "Expected the ARM32 release APK.");
    }
}
