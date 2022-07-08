<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"
		xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"

exclude-result-prefixes="xs"
version="1.0">
  <xsl:template match="/">
    <xsl:apply-templates select=".//mtef" />
  </xsl:template>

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

  <xsl:template match="slot">
    <m:r>
      <xsl:apply-templates/>
    </m:r>
  </xsl:template>

  <xsl:include href="xsl/char.xsl" />
  
</xsl:stylesheet>
