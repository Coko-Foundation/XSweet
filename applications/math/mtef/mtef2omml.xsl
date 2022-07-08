<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" exclude-result-prefixes="xs" version="3.0">

  <xsl:output method="xml" indent="no" />

  <xsl:strip-space elements="*" />

  <xsl:template match="/">
    <xsl:apply-templates select=".//mtef" />
  </xsl:template>
  
  <xsl:template match="mtef/descendant::*[descendant::char]">
    <xsl:apply-templates />
  </xsl:template>

  <xsl:template match="*" />
  
  <xsl:template match="mtef[equation_options = 'inline']">
    <m:oMath xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math">
      <xsl:apply-templates select="pile | slot"/>
    </m:oMath>
  </xsl:template>

  <xsl:template match="mtef[equation_options = 'block']">
    <m:oMath>
      <xsl:apply-templates select="pile | slot"/>
    </m:oMath>
  </xsl:template>

  <xsl:include href="omml/char.xsl" />
  <xsl:include href="params/private-chars.xsl" />
  
</xsl:stylesheet>
