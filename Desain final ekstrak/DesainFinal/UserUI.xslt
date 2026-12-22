<?xml version="1.0" encoding="utf-8"?>
<!-- DESAIN FINAL: item menu di Window > Dockers (commandBar 3eaa9bbe-... di DrawUI.xml v25).
     Diletakkan PALING ATAS daftar: daftar Dockers panjang dan bagian bawahnya terpotong layar (temuan uji Tahap 3).
     Catatan uji 1 Des: Corel hanya menerapkan ini ke workspace BARU. Workspace yang sudah ada (_default.cdws) tetap
     menyimpan posisi lama di paling bawah, jadi jalan utama membuka panel adalah tombol pintas Ctrl+Alt+D (AppUI.xslt). -->
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:frmwrk="Corel Framework Data"
                exclude-result-prefixes="frmwrk">
  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>
  <frmwrk:uiconfig>
    <frmwrk:applicationInfo name="CorelDRAW" framework="CorelDRAW" userConfiguration="true"/>
  </frmwrk:uiconfig>

  <xsl:template match="node()|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="//commandBarData[@guid='3eaa9bbe-28fd-4672-9128-02974ee96332']/menu">
    <xsl:copy>
      <xsl:apply-templates select="@*"/>
      <item guidRef="f40fad38-2cef-401a-b62d-4a8d5ab33339"/>
      <xsl:apply-templates select="node()[not(self::item[@guidRef='f40fad38-2cef-401a-b62d-4a8d5ab33339'])]"/>
    </xsl:copy>
  </xsl:template>
</xsl:stylesheet>
