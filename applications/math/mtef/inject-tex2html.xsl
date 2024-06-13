<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xsw="http://coko.foundation/xsweet" xpath-default-namespace="http://www.w3.org/1999/xhtml"
  xmlns="http://www.w3.org/1999/xhtml" exclude-result-prefixes="#all">

  <!-- Note the default namespace for matching (given above) is
     "http://www.w3.org/1999/xhtml" -->


  <xsl:output method="xml" indent="no" omit-xml-declaration="yes" />
  
  <!-- By default (when not matched with a template of higher priority)
       copy any element and its attributes. -->
  <xsl:template match="node() | @*">
    <xsl:copy>
      <xsl:apply-templates select="node() | @*"/>
    </xsl:copy>
  </xsl:template>

    <!-- Remove img and Inject the converted text files into html-->
  <xsl:template match="img[ends-with(@src,'.wmf')]">    
    <xsl:choose>
      <xsl:when test="count(parent::node()/child::node()) &gt; 1">
      <math-inline>
        <xsl:variable name="textpath" select="unparsed-text(replace(./@src,'.wmf','.xml'))" />
        <xsl:value-of select="replace($textpath,'\$\$','\\\\')" />
      </math-inline>
      </xsl:when>
      <xsl:otherwise>
        <math-display>
          <xsl:variable name="textpath" select="unparsed-text(replace(./@src,'.wmf','.xml'))" />
          <xsl:value-of select="replace($textpath,'\$\$','\\\\')" />
        </math-display>
      </xsl:otherwise>
    </xsl:choose>    
  </xsl:template>
</xsl:stylesheet>
