package com.homeboard.homeboard_flutter;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class BackupPolicy {
    private BackupPolicy() {}
    public static void entries(List<String> archiveNames, Set<String> manifestFiles, List<String> photoNames) {
        if (photoNames.size() > 1000 || archiveNames.size() > 1002 || new HashSet<>(archiveNames).size() != archiveNames.size()) throw new IllegalArgumentException("Invalid backup entries.");
        Set<String> expected = new HashSet<>();
        expected.add("board.json");
        for (int i = 0; i < photoNames.size(); i++) {
            String name = "photos/" + i + ".img";
            if (!name.equals(photoNames.get(i))) throw new IllegalArgumentException("Invalid backup photo path.");
            expected.add(name);
        }
        if (!expected.equals(manifestFiles)) throw new IllegalArgumentException("Unexpected backup manifest files.");
        expected.add("manifest.json");
        if (!expected.equals(new HashSet<>(archiveNames))) throw new IllegalArgumentException("Unexpected archive files.");
    }
}
