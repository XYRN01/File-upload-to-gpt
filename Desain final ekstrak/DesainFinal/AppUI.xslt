<?xml version="1.0" encoding="utf-8"?>
<!-- DESAIN FINAL: menyisipkan item wpfhost + docker ke UI CorelDRAW (DrawUI.xml). -->
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:frmwrk="Corel Framework Data"
                exclude-result-prefixes="frmwrk">
  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>
  <frmwrk:uiconfig>
    <frmwrk:applicationInfo name="CorelDRAW" framework="CorelDRAW"/>
  </frmwrk:uiconfig>

  <xsl:template match="node()|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="uiConfig/items">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
      <itemData guid="73228efe-f9d4-470e-aaf1-01e9d5bb5798"
                noBmpOnMenu="true"
                type="wpfhost"
                hostedType="Addons\DesainFinal\DesainFinal.dll,DesainFinal.DockerUI"
                enable="true"/>
      <!-- Sama dengan docker bawaan Corel (mis. Properties b9c96a22-...): checkButton + *Docker, TANPA dynamicCategory.
           dynamicCategory 2cc24a3e (Macros) membuat tombol pintas tidak menjalankan apa pun (Corel mencari dynamicCommand
           makro); temuan 5 Des 2026. Item muncul di Customization lewat kategori &Window (template customizationList). -->
      <itemData guid="f40fad38-2cef-401a-b62d-4a8d5ab33339"
                noBmpOnMenu="true"
                type="checkButton"
                check="*Docker('53440b00-5ca0-47c6-ba4a-f1b26ed6afd3')"
                userCaption="DESAIN FINAL"
                enable="true"/>
    </xsl:copy>
  </xsl:template>

  <!-- Tombol pintas bawaan Ctrl+Alt+D: buka/tutup docker DESAIN FINAL (0.4.1).
       Tabel utama DrawUI.xml v25 bc175625-...; Ctrl+Alt+D tidak dipakai Corel. CATATAN (5 Des 2026): workspace pengguna
       (.cdws) MENYIMPAN salinan tabel pintas sendiri yang menimpa tabel ini, jadi Ctrl+Alt+D hanya berlaku di workspace
       baru / setelah reset. Pengguna lama memasang sendiri lewat Tools > Options > Customization > Commands. -->
  <xsl:template match="//shortcutKeyTables/table[@tableID='bc175625-191c-4b95-9053-756e5eee26fe']">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
      <keySequence itemRef="f40fad38-2cef-401a-b62d-4a8d5ab33339"><key ctrl="true" alt="true">d</key></keySequence>
    </xsl:copy>
  </xsl:template>

  <!-- Tools > Options > Customization > Commands: daftar kategori berasal dari uiConfig/customizationList/container/modeData.
       "All (Show All Items)" hanya menggabungkan kategori tetap; dynamicCategory (Macros) saja tidak cukup (temuan 5 Des 2026).
       Docker bawaan Corel terdaftar sebagai <item guidRef> di kategori &Window (modeData 6c91d5ab-... di DrawUI.xml v25).
       Bila kategori itu tidak ada (versi Corel lain), buat kategori sendiri "DESAIN FINAL". -->
  <xsl:template match="uiConfig/customizationList/container/modeData[@guid='6c91d5ab-d648-4364-96fb-3e71bcfaf70d']">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
      <xsl:if test="not(item[@guidRef='f40fad38-2cef-401a-b62d-4a8d5ab33339'])">
        <item guidRef="f40fad38-2cef-401a-b62d-4a8d5ab33339"/>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="uiConfig/customizationList/container[1]">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
      <xsl:if test="not(../container/modeData[@guid='6c91d5ab-d648-4364-96fb-3e71bcfaf70d']) and not(modeData[@guid='b3a1f0d2-7c4e-4d5a-9e61-0df1a2c3e4f5'])">
        <modeData guid="b3a1f0d2-7c4e-4d5a-9e61-0df1a2c3e4f5" userCaption="DESAIN FINAL">
          <item guidRef="f40fad38-2cef-401a-b62d-4a8d5ab33339"/>
        </modeData>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="uiConfig/dockers">
    <xsl:copy>
      <xsl:apply-templates select="node()|@*"/>
      <dockerData guid="53440b00-5ca0-47c6-ba4a-f1b26ed6afd3"
                  userCaption="DESAIN FINAL"
                  wantReturn="true"
                  focusStyle="noThrow">
        <container>
          <item dock="fill" margin="0,0,0,0" minItemWidth="360" minItemHeight="400" guidRef="73228efe-f9d4-470e-aaf1-01e9d5bb5798"/>
        </container>
      </dockerData>
    </xsl:copy>
  </xsl:template>
</xsl:stylesheet>
