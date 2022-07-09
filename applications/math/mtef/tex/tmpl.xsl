<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:math="http://www.w3.org/2005/xpath-functions/math" xmlns:f="func" exclude-result-prefixes="xs" version="3.0">
  
  <xsl:template match="tmpl[selector='tmINTEG']">
    <xsl:apply-templates select="*[preceding-sibling::*[1][self::sym]]" />
    <xsl:text>_{</xsl:text>
    <xsl:apply-templates select="*[preceding-sibling::*[1][self::sub]]" />
    <xsl:text>}^{</xsl:text>
    <xsl:apply-templates select="*[preceding-sibling::*[1][not(self::sym) and not(self::sub) and descendant::char]]" />
    <xsl:text>}</xsl:text>
  </xsl:template>

  <xsl:template match="tmpl[selector='tmSUP']">
    <xsl:text>^{</xsl:text>
    <xsl:apply-templates select="slot[descendant::char]" />
    <xsl:text>}</xsl:text>
  </xsl:template>

  <xsl:template match="tmpl[selector='tmSUBSUP']">
    <xsl:apply-templates select="slot[preceding-sibling::*[1][self::sym]]" />
    <xsl:text>_{</xsl:text>
    <xsl:apply-templates select="slot[preceding-sibling::*[1][self::sub]]" />
    <xsl:text>}^{</xsl:text>
    <xsl:apply-templates select="slot[preceding-sibling::*[1][not(self::sym) and not(self::sub) and descendant::char]]" />
    <xsl:text>}</xsl:text>
  </xsl:template>
</xsl:stylesheet>
