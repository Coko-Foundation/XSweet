<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:template match="/|node()|*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="body">
    <body>
      <container id="main">
	<xsl:apply-templates />
      </container>
    </body>
  </xsl:template>
  <xsl:template match="img">
    <img class="{@class}" src="{@src}" />
  </xsl:template>    
</xsl:stylesheet>
