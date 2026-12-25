package com.aryavedics.veda_ui

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import java.security.MessageDigest

/**
 * Who may read a Véda app's feed: only another Véda app, proven two ways.
 *
 *  1. its package name is one of the family's, and
 *  2. the certificate it is signed with is one of OUR certificates, pinned
 *     below. A certificate cannot be faked: an app signed with anyone else's
 *     key can use our package name but will never match these fingerprints.
 *
 * This replaces Android's "same signing key" permission, so each app can keep
 * its own key (Véda's is Google Play's, and cannot be exported) and still talk
 * to the others. See veda_ui/BRIDGE.md.
 *
 * Add a companion app's Play app signing certificate here when it is created
 * in Play Console. The Android debug key is deliberately NOT listed: it is a
 * test key, not one to trust inside a shipped app.
 */
object FamilyKeys {
    val PACKAGES = setOf(
        "com.aryavedics.skin",
        "com.aryavedics.sun",
        "com.aryavedics.lifestyle",
        "com.aryavedics.cycle",
        "com.aryavedics.routine",
        "com.aryavedics.allergy",
        "com.aryavedics.curio",
        "com.aryavedics.kitchen",
        "com.aryavedics.sleep",
        "com.aryavedics.hair",
        "com.aryavedics.today",
        "com.aryavedics.learn",
        "com.aryavedics.garden",
        "com.aryavedics.pantry",
        "com.aryavedics.pets",
        "com.aryavedics.smile",
        "com.aryavedics.beauty",
        "com.aryavedics.biome",
        "com.aryavedics.eyes",
        "com.aryavedics.storybook",
    )

    /** SHA-256 fingerprints of our signing certificates, upper-case with colons. */
    val CERTS = setOf(
        // Upload key (what builds installed straight from a file have).
        "AC:69:89:AB:D4:1A:0A:A3:11:00:B3:4F:83:69:55:BF:7F:3C:D7:57:CC:BB:D9:E7:C5:97:30:63:28:16:20:9D",
        // Each app's Google Play app signing keys, from Play Console, App signing:
        // the current one, its quantum-ready twin, and the one used before the
        // upgrade of November 2026, which older installs and phones still carry.
        // Véda
        "83:95:B2:06:74:AD:92:00:AE:C4:90:72:1E:6C:A1:5E:BB:10:8A:0C:57:59:04:7D:C5:3C:33:2F:CC:57:79:96",
        "EF:27:37:25:AE:79:32:CD:84:AB:66:BD:FE:8C:E8:2E:01:37:73:E2:B1:50:65:35:69:8D:E1:2B:4F:2F:56:B6",
        "D2:EA:7E:CE:A4:E4:C5:7A:A4:CA:A4:F4:B6:DF:BF:B2:9A:7F:34:72:83:E6:5A:90:3C:C4:72:CD:A0:AB:AA:57",
        // Véda Sun
        "D0:F2:64:B0:53:D5:E9:03:76:9E:58:F4:FC:02:9E:41:02:E0:1F:97:E0:9B:62:EA:29:36:23:19:F3:00:EB:F1",
        "CE:D8:19:79:6D:6E:A7:F6:06:81:51:7F:3F:A9:15:C5:01:27:68:F2:C1:74:99:CF:4F:55:C4:2F:4A:2D:66:04",
        "BC:65:10:DF:68:E1:94:C1:FE:97:D9:D7:0D:07:43:31:98:A4:A1:23:91:04:AE:A0:AA:F4:D4:B8:53:DB:4F:01",
        // Véda Lifestyle
        "0F:A0:82:B6:54:CF:58:15:48:47:7C:E4:DE:C0:E2:C9:13:5E:82:DA:14:F1:75:C1:E9:23:76:7D:7A:09:11:08",
        "4D:54:D9:F6:BD:A6:F4:4A:C6:67:E1:BC:90:2A:01:78:3F:53:17:0F:2A:F2:F6:BD:26:DB:E2:25:C1:E1:92:5D",
        "30:8C:89:4F:D7:4B:B1:40:5C:0E:80:C1:8A:BD:FC:CC:4D:AA:E5:E9:8A:42:44:3C:10:E7:14:4F:8D:EB:BA:A4",
        // Véda Cycle
        "E0:8D:19:55:92:46:8A:85:71:B1:F3:F7:7E:AA:A2:7F:D3:A4:F4:76:F5:C1:DA:6D:2B:E2:6A:24:E0:69:EC:3C",
        "60:15:55:78:0B:80:2C:73:F4:C1:FD:78:6E:00:06:13:BA:F6:DE:7D:88:17:33:A6:13:7B:A2:3B:55:EF:8F:36",
        "28:F1:31:BC:50:45:08:7F:6E:16:4B:94:04:20:7B:5B:77:23:42:72:4F:BB:CC:B3:69:75:90:55:59:32:6D:BE",
        // Véda Routine
        "75:3A:B4:97:E7:BF:B0:E2:17:3F:01:F5:0B:E5:31:F7:71:D6:CB:02:41:8C:89:DE:3C:BF:D4:C6:BE:C4:FA:C6",
        "79:EA:7B:DA:4E:27:AA:2F:B3:18:B3:22:6A:CA:ED:A8:FA:D0:7E:8B:1F:84:90:EB:C0:53:A5:B7:5D:21:A4:9A",
        "33:90:9C:A1:37:59:ED:A5:D0:E8:FA:81:2D:16:64:56:97:FE:99:0F:BB:7C:06:19:53:98:15:CC:AB:BF:D0:CF",
        // Véda Allergy
        "EA:8C:9E:BB:F8:EE:A1:D7:B8:CA:2B:2C:1F:32:E0:99:9B:08:76:CE:02:0F:8F:61:CD:5F:FA:77:04:5D:71:78",
        "73:0F:C7:07:9D:92:78:7D:28:01:A3:96:4B:6C:F9:80:B7:9A:F1:90:64:7A:18:70:07:45:B7:C1:FB:A0:A5:94",
        "F2:0A:AE:8B:4C:28:DC:64:73:BC:7C:1B:29:16:E5:32:BC:9F:6A:D4:9D:50:B1:36:7D:FD:5A:78:6E:80:AA:2D",
        // Véda Curio
        "D6:C7:BB:47:61:34:3A:F8:A7:7A:9B:DD:BE:AD:36:CC:2D:BC:D2:E0:A8:F5:2A:32:84:BD:A6:E2:81:11:12:0E",
        "A7:AE:F1:7C:C7:C1:B7:14:D6:39:A6:CD:C2:7D:CD:2F:4B:54:74:BB:19:FF:9E:DB:80:AF:03:DA:7A:85:99:7A",
        "61:7D:0A:62:D7:96:70:D3:CC:09:CD:9B:3B:F9:49:7F:6D:D0:E2:35:08:B7:DE:6E:11:F0:08:9C:A8:9D:4F:EB",
        // Véda Kitchen
        "A2:4F:88:1F:22:BD:C5:55:9C:B1:30:80:4D:65:B3:DA:49:11:DC:13:27:08:5B:38:7A:C9:0D:B0:D0:6C:A3:14",
        "C4:63:89:21:C8:94:DB:28:EC:9C:3C:D1:45:A7:0B:84:2B:13:B1:D9:11:DF:8E:48:40:E9:A4:A8:31:20:E3:EC",
        "A4:CA:89:68:7B:AE:57:2F:CC:BC:A0:8B:31:6F:DE:14:77:32:30:03:E3:1E:CE:58:D9:EF:00:7C:CA:C0:15:63",
        // Véda Sleep
        "47:5E:F8:0E:81:2C:07:36:AC:A8:7E:C9:7A:7C:67:24:B1:66:78:D7:14:18:2E:63:20:1D:D7:7A:8A:3C:67:CE",
        "9D:6B:D3:55:E4:42:3D:D4:84:CB:F3:ED:67:B7:06:72:31:86:52:B5:B8:88:77:4E:BE:E0:F1:6C:8B:64:21:F1",
        "C0:2F:4B:C6:6A:C5:EB:70:1F:11:EB:C1:F5:F5:36:63:50:CA:BB:2B:21:91:72:F7:26:D6:88:04:52:DC:C9:7B",
        // Véda Hair
        "CE:ED:D2:3C:C4:33:E3:01:46:A2:30:23:43:16:B0:C8:43:B3:0A:1E:65:D8:D6:2C:EA:F7:03:44:CE:B7:1D:34",
        "2B:C4:DA:AA:A5:BA:7E:00:0F:1D:FE:7A:00:CA:95:A6:B6:5B:C4:36:7B:31:41:4D:A4:E5:3E:E7:E4:99:8A:B9",
        "09:BC:0C:DF:D3:2D:02:DB:E6:13:25:F3:15:35:C0:1E:71:3C:8B:C6:6E:00:23:A5:00:20:A3:65:97:B5:BD:97",
        // Véda Today
        "D8:55:68:A0:E1:A2:A3:DB:9F:65:4B:CC:01:84:E1:04:54:DD:4B:B3:82:D6:36:32:50:FB:60:CC:8A:16:23:10",
        "45:FF:F6:07:DF:3B:86:27:F3:D3:16:23:B4:5D:9B:74:B1:15:26:99:F0:21:19:F3:7C:1B:73:3C:21:8A:87:A9",
        "39:32:79:93:97:BE:67:BA:B3:71:C0:69:34:73:94:7A:0B:41:6C:EC:D8:FF:DE:74:31:5C:D1:B5:8A:E2:54:17",
        // Véda Learn
        "88:E3:42:F8:74:8C:F1:20:48:9E:DA:53:D1:8C:2C:55:80:47:0A:F6:CE:AE:47:1C:1B:32:1D:2B:A6:8F:DD:FE",
        "6E:CE:31:AB:97:78:35:7E:FB:F4:FA:11:FD:18:54:A7:9D:77:2B:76:63:9D:6C:48:D4:90:1E:87:D1:31:D5:74",
        "FA:5F:BB:E0:E8:33:EB:ED:35:22:8D:9A:5C:83:58:B6:6B:90:7F:80:53:E8:EE:2F:5B:42:44:D1:C4:6A:D3:E1",
        // Véda Garden
        "02:AB:7B:9F:13:EB:41:B6:13:D2:A0:0E:9D:F5:D9:5D:C9:C4:2C:8E:14:33:9E:67:44:85:0A:8F:28:DF:5B:CE",
        "C2:1F:C0:05:33:7C:6B:AB:F7:FF:BF:13:64:B7:31:80:79:04:50:11:6A:78:27:0F:46:F7:6F:C3:2F:E2:68:AC",
        "1A:13:CF:A7:86:C9:C9:5D:AB:5E:39:F0:80:B9:71:53:A5:7C:F0:0B:AF:9A:96:11:F3:86:50:65:B2:BE:D6:81",
        // Véda Pantry
        "1E:58:8B:8E:78:2E:70:6C:17:F3:A4:B7:87:CA:79:B8:2F:7D:15:BB:AE:63:6C:F1:78:E0:2F:6A:63:F0:25:66",
        "C2:4B:00:B9:48:B6:27:D2:5E:C6:A0:19:49:70:7D:DD:95:06:89:D9:6F:6C:61:A6:3A:56:D3:B7:4C:EF:2E:C8",
        "69:C2:27:83:18:6C:46:63:C9:3F:CC:13:EB:D2:20:B7:D3:50:5C:27:96:85:8D:03:A4:DF:D4:B9:8C:EA:B4:EA",
        // Véda Pets
        "D4:DA:FB:95:02:E0:45:63:96:3B:86:E9:22:5F:23:3B:40:04:BA:05:6E:E6:F9:9E:ED:5E:53:00:B0:2B:24:0A",
        "BC:FF:C7:C2:97:72:25:31:A1:D0:9A:1E:3F:4B:CF:98:0A:D9:31:90:68:B5:3C:13:95:DA:E9:AC:0F:20:0E:F7",
        "E7:2D:09:C4:B8:20:37:7E:5B:67:87:C4:A4:FA:7F:06:F0:EA:FA:87:A5:D3:89:6F:3E:6A:2E:30:94:23:05:8C",
        // Véda Smile
        "7B:19:05:1B:A4:40:8C:41:BE:2E:58:88:16:6A:5F:98:1B:C5:54:4D:6A:02:6C:CD:15:85:3D:69:5D:57:89:6F",
        "57:F2:F6:BA:8E:38:F2:FD:E8:4E:46:A3:A2:C0:EA:FD:24:BB:CC:1D:B0:7F:53:76:CF:24:8D:7F:03:26:B5:B2",
        "4C:AB:CD:EE:04:21:11:72:54:0A:6E:F5:A1:E8:6E:A7:42:C4:34:E5:EF:34:B1:E3:36:90:08:0B:2C:65:A3:23",
        // Véda Beauty
        "42:07:70:47:82:D2:56:1F:17:7C:74:D2:12:BE:14:5C:2C:8A:46:87:6B:97:28:0C:B9:12:AA:5A:24:12:C1:60",
        "3D:FE:3A:23:C2:91:5E:E3:64:20:5C:61:B8:B8:CF:19:A4:C0:6F:48:EE:A0:26:2A:7C:E8:D2:FE:03:7E:4D:7D",
        "CC:A3:05:AF:D1:92:C6:47:11:AD:42:62:7D:A1:CE:66:94:8E:8B:0E:A6:AA:3A:5B:6F:D7:BD:3A:F1:C0:48:75",
        // Véda Biome
        "BC:15:12:38:75:F9:9B:86:88:FF:1F:95:18:52:DD:23:51:E2:8A:6E:77:C2:14:29:2B:CD:54:DF:C3:FC:26:F4",
        "23:E4:AF:79:C5:7B:51:52:DD:51:AD:D1:51:EB:32:80:7B:A2:0F:60:81:E0:DE:8B:F0:C7:D6:AA:5E:CA:24:CD",
        "E3:3A:D7:0A:86:79:79:48:49:7A:3F:11:B5:25:B9:96:77:70:40:49:18:99:FC:28:F4:55:E4:0F:54:E1:5A:4E",
        // Véda Eyes
        "79:C7:F5:AF:92:41:CA:3C:DD:CC:BF:5E:33:29:7D:D3:4B:EA:EF:D8:97:C3:7B:4F:12:15:DF:D6:D4:9B:8F:88",
        "D6:77:DE:CA:6A:E6:A8:56:4C:DE:E0:7B:E7:8D:46:A3:56:03:AC:97:60:E9:C8:A1:CE:63:6E:F0:81:3E:31:30",
        "B4:71:B7:41:5F:29:8E:DC:71:E1:FE:BD:94:18:C7:54:A1:FC:CF:A0:A6:7D:E1:8E:D8:F7:99:3B:48:AB:F2:49",
        // Storybook
        "E5:D5:36:5B:AF:EB:00:0C:60:4B:36:51:CF:20:43:F6:4A:45:45:4E:F1:9F:D8:3C:58:4C:31:0F:70:58:06:AD",
        "29:42:C6:D6:70:36:16:F7:29:2B:99:6A:32:0F:07:96:80:98:58:98:2E:AF:2B:AE:FB:C9:AC:6F:B7:9D:6D:36",
        "2B:00:98:27:F9:ED:33:8A:B5:C2:6B:54:31:A7:46:34:C3:35:69:49:03:21:86:20:1F:FB:8D:FF:EE:9D:C2:B6",
    )

    /** True if [uid] belongs to an app of the family signed with one of our certificates. */
    fun isFamily(context: Context, uid: Int): Boolean {
        if (uid == android.os.Process.myUid()) return true
        val pm = context.packageManager
        val packages = pm.getPackagesForUid(uid) ?: return false
        return packages.any { it in PACKAGES && signedByUs(pm, it) }
    }

    /** What stands behind a content authority on this phone. */
    enum class Authority { NONE, OURS, OTHER }

    /**
     * The reading side of [isFamily]: before this app asks [authority] for
     * anything (a feed, a backup, a restore, a Patron flag), find out which app
     * answers for it. OURS is one of the family's apps, signed with one of our
     * certificates, answering for its own "<package>.link" authority; OTHER is
     * anything else (an app that took the name, or an authority that is not its
     * package's); NONE means nothing answers, which the caller reports as not
     * installed. Checked afresh on every call, never remembered.
     */
    fun checkAuthority(context: Context, authority: String): Authority {
        val pm = context.packageManager
        val provider = try {
            pm.resolveContentProvider(authority, 0)
        } catch (e: Exception) {
            null
        } ?: return Authority.NONE
        val pkg = provider.packageName
        if (authority != "$pkg.link") return Authority.OTHER
        if (pkg == context.packageName) return Authority.OURS
        return if (pkg in PACKAGES && signedByUs(pm, pkg)) Authority.OURS else Authority.OTHER
    }

    private fun signedByUs(pm: PackageManager, pkg: String): Boolean = try {
        val certs: List<ByteArray> = if (Build.VERSION.SDK_INT >= 28) {
            val info = pm.getPackageInfo(pkg, PackageManager.GET_SIGNING_CERTIFICATES)
            val signers = info.signingInfo?.apkContentsSigners ?: emptyArray()
            signers.map { it.toByteArray() }
        } else {
            @Suppress("DEPRECATION")
            val info = pm.getPackageInfo(pkg, PackageManager.GET_SIGNATURES)
            @Suppress("DEPRECATION")
            (info.signatures ?: emptyArray()).map { it.toByteArray() }
        }
        certs.isNotEmpty() && certs.all { sha256(it) in CERTS }
    } catch (e: Exception) {
        false
    }

    private fun sha256(bytes: ByteArray): String =
        MessageDigest.getInstance("SHA-256").digest(bytes)
            .joinToString(":") { "%02X".format(it) }
}
