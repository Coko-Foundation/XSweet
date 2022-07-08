<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" exclude-result-prefixes="xs" version="3.0">
  
  <xsl:template name="charhex">
    <xsl:param name="mt_code_value"/>
    <xsl:choose>
      <xsl:when test="$mt_code_value=$map-private-to-unicode/charmap/@private-hex">
	<xsl:apply-templates select="$map-private-to-unicode/charmap/@unicode-hex"/>	
      </xsl:when>
      <xsl:otherwise>
	<xsl:text disable-output-escaping="yes">&amp;#x</xsl:text>
	<xsl:value-of select="substring($mt_code_value, 2)"/>
	<xsl:text>;</xsl:text>
      </xsl:otherwise>
    </xsl:choose>      
  </xsl:template>

  <!-- Default char translation for mathmode -->
  <xsl:template match="char">
    <m:r>
      <w:rPr>
	<w:rFonts w:ascii="Cambria Math" w:hAnsi="Cambria Math"/>
      </w:rPr>
      <m:t>
        <xsl:call-template name="charhex">
          <xsl:with-param name="mt_code_value" select="mt_code_value/text()" />
        </xsl:call-template>
      </m:t>
    </m:r>
  </xsl:template>

  <!-- Default char translation for textmode -->
  <xsl:template match="char[variation = 'textmode']">
    <m:r>
      <m:t>
        <xsl:call-template name="charhex">
          <xsl:with-param name="mt_code_value" select="mt_code_value/text()" />
        </xsl:call-template>
      </m:t>
    </m:r>
  </xsl:template>
  
  <xsl:include href="params.xsl" />
  
</xsl:stylesheet>
