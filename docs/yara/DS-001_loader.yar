/*
 * DS-001 | Fake Minecraft Mod Loader
 * EXAMPLE detection rule, derived from the observed indicators of the obfuscated
 * Java loader distributed as a fake Minecraft mod.
 *
 * IMPORTANT:
 *   - This rule is a post-investigation suggestion, NOT part of the original
 *     analysis. It was not validated against a corpus of samples (no false
 *     positive/negative testing was performed).
 *   - A JAR is a ZIP archive. Local file headers store entry names UNCOMPRESSED,
 *     so entry-name strings can be matched directly without a zip-decoder.
 *   - The PowerShell invocation and AES configuration live inside compressed
 *     class files (com/example/trace/*), and thus require a YARA implementation
 *     able to scan inside archives to be matched via $a/$b.
 *
 * The rule matches on the observable ZIP structure (entry names) of the
 * artifact. Tighten "condition" depending on your engine capabilities.
 */

rule DS001_Fake_Minecraft_Mod_Loader
{
    meta:
        author      = "shwdaniel7"
        description = "Obfuscated Java dropper/loader disguised as a Minecraft mod (DS-001)"
        reference   = "https://bazaar.abuse.ch/sample/88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172"
        sha256      = "88b49b04b394d30ece4d4a30184d9d6a9ab4d623a1dee0c376a862702013b172"
        file_type   = "jar|zip"
        license     = "MIT"
        date        = "2026-09-11"

    strings:
        // PowerShell launch used to execute the dropped Stage 2
        $a = "Start-Process" nocase
        $b = "-WindowStyle Hidden" nocase
        $c = "-Verb RunAs" nocase

        // ZIP entry names (uncompressed local file headers)
        $zip     = { 50 4B 03 04 }
        $mnf     = "META-INF/MANIFEST.MF"
        $fabric  = "fabric.mod.json"
        $payload = "p.bin"
        $icon    = "icon.png"
        $trace   = "com/example/trace/"
        $tr_class= "TraceMod"
        $cfg      = "ConfigProvider"
        $evt      = "EventDispatcher"

    condition:
        uint16(0) == 0x4B50                      // ZIP/JAR magic at offset 0
        and $mnf and $fabric and $payload and $icon
        and #trace >= 3                          // 3 classes under com/example/trace/
        and $tr_class and $cfg and $evt
        and filesize < 10MB
}