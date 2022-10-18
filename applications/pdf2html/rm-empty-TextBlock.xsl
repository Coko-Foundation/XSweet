<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xml" indent="yes" />
  <xsl:preserve-space elements="*"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  
  <xsl:template match="alto:TextBlock[not(*)]" />
  
  <xsl:template match="alto:TextBlock[count(alto:TextLine) = 1
		       and count(alto:TextLine/alto:String) = 1 
		       and matches(alto:TextLine/alto:String/@CONTENT,'^[0-9]+$')]" />
  <xsl:template match="alto:TextBlock[count(alto:TextLine) = 1
		       and count(alto:TextLine/alto:String) = 3
		       and matches(alto:TextLine/alto:String[1]/@CONTENT,'^[0-9]+$')
		       and matches(alto:TextLine/alto:String[2]/@CONTENT,'^of$')
		       and matches(alto:TextLine/alto:String[3]/@CONTENT,'^[0-9]+$')]" />

</xsl:stylesheet>
