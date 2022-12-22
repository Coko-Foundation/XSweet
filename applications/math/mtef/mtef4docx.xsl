<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:mtef="https://coko.foundation/mtef" version="3.0">
  <xsl:param name="rels" select="document()/_rels/document.xml.rels" /> 
  <xsl:template match="/ | node() | @*">
    <xsl:copy>
      <xsl:apply-templates select="node() | @*"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="o:OLEObject">
    <xsl:variable name="id" select="@r:id"/>
    <xsl:variable name="filename" select="$rels/Relationships/Relationship/@Target[@Id=$id]"/>
    <mtef:math>
      <xsl:copy-of select="parse-xml($mtef[$filename])"/>
    </mtef:math>
  </xsl:template>  
</xsl:stylesheet>
