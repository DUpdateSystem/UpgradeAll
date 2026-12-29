package net.xzos.upgradeall

import java.io.File
import javax.xml.parsers.DocumentBuilderFactory
import javax.xml.xpath.XPathFactory
import org.junit.Assert.assertEquals
import org.junit.Test

class BackupRulesTest {
    @Test
    fun automaticBackupAndTransferExcludeRawPeerStateAndCache() {
        val parser = DocumentBuilderFactory.newInstance().newDocumentBuilder()
        val xpath = XPathFactory.newInstance().newXPath()
        val exclusions = listOf(
            "getter/var/lib/getter/peer",
            "getter/cache.db",
            "getter/cache.db-journal",
            "getter/cache.db-wal",
            "getter/cache.db-shm",
        )
        val rules = mapOf(
            "backup_rules" to listOf("/full-backup-content"),
            "data_extraction_rules" to listOf("/data-extraction-rules/cloud-backup", "/data-extraction-rules/device-transfer"),
        )
        for ((name, sections) in rules) {
            val doc = parser.parse(File("src/main/res/xml/$name.xml"))
            for (section in sections) {
                for (suffix in listOf(".xml", ".xml.bak")) {
                    val path = "${DataBackupHost.LEGACY_PREFS_NAME}$suffix"
                    val match = "$section/exclude[@domain='sharedpref' and @path='$path']"
                    assertEquals("$name: $match", "1", xpath.evaluate("count($match)", doc))
                }
                val webDav = "$section/exclude[@domain='sharedpref' and @path='${DataBackupHost.PREFS_NAME}.xml']"
                assertEquals("$name: $webDav", "0", xpath.evaluate("count($webDav)", doc))
                for (path in exclusions) {
                    val match = "$section/exclude[@domain='file' and @path='$path']"
                    assertEquals("$name: $match", "1", xpath.evaluate("count($match)", doc))
                }
            }
        }
    }
}
