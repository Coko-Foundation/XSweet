<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
  xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsw="http://coko.foundation/xsweet"
  exclude-result-prefixes="#all">
  <xsl:template match="/">
    <html>
      <xsl:apply-templates select="//alto:Page"/>
    </html>
  </xsl:template>
  <xsl:template match="alto:Page">
    <body>
      <xsl:apply-templates />
    </body>
  </xsl:template>
  <xsl:template match="alto:TextBlock">
    <div>
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="alto:TextLine[not(position()=last())]">
      <xsl:apply-templates />
      <xsl:text>&#x20;</xsl:text>
  </xsl:template>
  <xsl:template match="alto:String">
    <xsl:value-of select="@CONTENT"/>
  </xsl:template>
  <xsl:template match="alto:SP">
    <xsl:text>&#x20;</xsl:text>
  </xsl:template>
</xsl:stylesheet>
