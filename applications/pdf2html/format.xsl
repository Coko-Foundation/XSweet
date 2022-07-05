<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:include href="auto-tag.xsl" />
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="span">
    <xsl:apply-templates />
    <!--xsl:text>&#x20;</xsl:text-->
  </xsl:template>
  <xsl:template match="span[count(*) = 0
                            and (count(../span) &gt; 1 or boolean(..[self::td]))
                            and @font-style
                            and not(@class=ancestor::div[1]/@class)
			    ]">
    <xsl:choose>
      <xsl:when test="@font-style='bold' or @family-style='bold'">
	<b><xsl:apply-templates /></b>
      </xsl:when>
      <xsl:when test="@font-style='italics' or @family-style='italic'">
	<i><xsl:apply-templates /></i>
      </xsl:when>
      <xsl:when test="@font-style='bold italics'">
	<b><i><xsl:apply-templates /></i></b>
      </xsl:when>
      <xsl:when test="@font-style='superscript'">
	<sup><xsl:apply-templates /></sup>
      </xsl:when>
      <xsl:when test="@font-style='subscript'">
	<sub><xsl:apply-templates /></sub>
      </xsl:when>
      <xsl:otherwise>
	<xsl:apply-templates />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="trx">
    <xsl:for-each-group select="*" group-starting-with="td[not(@pHPOS) 
							   or (@HPOS) &lt; (@pHPOS)+5]">
      <tr>
	<xsl:apply-templates select="current-group()" />
      </tr>
    </xsl:for-each-group>
  </xsl:template>
  <xsl:template match="div[@data-alto-name='Page']">
    <xsl:apply-templates />
  </xsl:template>
  <xsl:template match="body">
    <body>
      <container id="main">
	<xsl:apply-templates />
      </container>
    </body>
  </xsl:template>
</xsl:stylesheet>
