<?xml version="1.0" encoding="utf-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc" xpath-version="2.0" xmlns:c="http://www.w3.org/ns/xproc-step" version="1.0">

  <p:input port="source">
    <p:document href="$document-xml"/>
  </p:input>

  <p:output port="result" primary="true" sequence="true">
    <p:pipe port="result" step="secondary-storage"/>
  </p:output>

  <p:xslt name="doc-split" version="3.0">
    <p:with-option name="output-base-uri" select="p:base-uri()"/>
    <p:input port="stylesheet">
      <p:document href="split-for-xsweet.xsl"/>
    </p:input>
    <p:input port="parameters">
      <p:empty />
    </p:input>
  </p:xslt>

  
  <p:store>
    <p:with-option name="href" select="toc.xml" />
  </p:store>
  
  <p:for-each name="secondary-storage">
    <p:iteration-source select=".">
      <p:pipe step="doc-split" port="secondary" />
    </p:iteration-source>
    <p:output port="result">
      <p:pipe port="result" step="store"/>
    </p:output>
    <p:store name="store">
      <p:with-option name="href" select="document-uri(.)" />
    </p:store>
  </p:for-each>

</p:declare-step>
