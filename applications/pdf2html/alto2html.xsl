<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
  xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsw="http://coko.foundation/xsweet"
  exclude-result-prefixes="#all">
  <xsl:param name="superstyle" select="'vertical-align:baseline; position:relative; top:-0.4em;'"/>
  <xsl:param name="substyle" select="'vertical-align:baseline; position:relative; top:0.4em;'"/>
  <xsl:template match="/">
    <html>
      <head>
	<xsl:apply-templates select="//alto:Styles"/>
      </head>
      <body>
	<xsl:apply-templates select="//alto:Page"/>
      </body>
    </html>
  </xsl:template>
  <xsl:template match="alto:Styles">
    <style>
      <xsl:apply-templates />
    </style>
  </xsl:template>
  <xsl:template match="alto:Page">
    <!--TODO: Page-breaks yet to be handled-->
    <div>
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="alto:TextBlock">
    <div>
     <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
       <xsl:apply-templates />
    </div>
  </xsl:template>
  <xsl:template match="alto:TextStyle">
    .<xsl:value-of select="@ID"/> {
       <xsl:if test="@FONTTYPE">
         font-family: <xsl:apply-templates select="@FONTTYPE"/>;
       </xsl:if>
       <xsl:if test="@FONTSIZE">
         font-size: <xsl:apply-templates select="@FONTSIZE"/>;
       </xsl:if>
       <xsl:if test="@FONTSTYLE='italics' or @FONTSTYLE='bold italics'">
         font-style: italic;
       </xsl:if>
       <xsl:if test="@FONTSTYLE='bold' or @FONTSTYLE='bold italics'">
         font-weight: bold;
       </xsl:if>
       <xsl:if test="@FONTSTYLE='superscript'">
	 <xsl:value-of select="$superstyle"/>
       </xsl:if>
       <xsl:if test="@FONTSTYLE='subscript'">
	 <xsl:value-of select="$substyle"/>
       </xsl:if>
    }
  </xsl:template>
  <xsl:template match="alto:TextLine">
    <span>
     <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
       <xsl:apply-templates />
      <!--Handling line-breaks here-->
      <xsl:if test="*[not(position()=last())] or *[not(matches(.,'(\-|­)$'))]">
	<xsl:text>&#x20;</xsl:text>
      </xsl:if>
    </span>
  </xsl:template>
  <xsl:template match="alto:String">
    <span>
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:value-of select="@CONTENT"/>
    </span>
  </xsl:template>
  <xsl:template match="alto:SP">
    <xsl:text>&#x20;</xsl:text>
  </xsl:template>
</xsl:stylesheet>
