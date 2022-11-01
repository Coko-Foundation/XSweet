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
  <xsl:template match="head">
    <xsl:copy>
      <xsl:apply-templates select="node()|*" />
      <link rel="stylesheet" href="/css/results.css" /> 
    </xsl:copy>
  </xsl:template>
  <xsl:template match="body">
    <body>
      <container id="main">
	<xsl:apply-templates />
      </container>
    </body>
  </xsl:template>
  <xsl:template match="h1[@class]">
    <h1 class="{@class}">
      <xsl:apply-templates />
    </h1>
  </xsl:template>
  <xsl:template match="h3[@class]">
    <h3 class="{@class}">
      <xsl:apply-templates />
    </h3>
  </xsl:template>
  <xsl:template match="img[@src and @class]">
    <img class="{@class}" src="{@src}" width="{@width}" height="{@height}"/>
  </xsl:template>
  <xsl:template match="meta[@charset]">
    <meta charset="{@charset}" />
  </xsl:template>
  <xsl:template match="img[@src and not(@class)]">
    <img src="{@src}" width="{@width}" height="{@height}"/>
  </xsl:template>
  <xsl:template match="div[@data-alto-mode and count(descendant::*) &gt; 4]">
    <div data-alto-mode="{@data-alto-mode}">
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <!--Begining of the instructions that handles page-break--> 
  <xsl:template match="div[following-sibling::*[1][local-name(.)='br' and @class='page-break']
		         and following-sibling::*[2][matches(normalize-space(.),'^[a-z]')]
			 ]" >
    <div>
      <xsl:apply-templates />
      <xsl:apply-templates select="following-sibling::*[2]/*"/>
    </div>
  </xsl:template>
  <xsl:template match="br[@class='page-break' and matches(normalize-space(following-sibling::*[1]),'^[a-z]')]" />
  <xsl:template match="div[matches(normalize-space(.),'^[a-z]')
		       and preceding-sibling::*[1][local-name(.)='br' and @class='page-break']
		       and preceding-sibling::*[2]
		       ]" />
  <!--End of the instructions that handles page-break--> 
  <xsl:template match="a|meta|link|table[@class]">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="span">
    <xsl:apply-templates />
  </xsl:template>

</xsl:stylesheet>
