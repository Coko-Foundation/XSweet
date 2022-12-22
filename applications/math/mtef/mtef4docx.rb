#!/usr/bin/ruby
#injecting mtef-xml into document.xml (unzipped from docx)
require 'mathtype'
require 'nokogiri'
#puts "injecting MathType-MTEF-XML into document.xml"
docx_dir=ARGV[0]
#puts "unzipped_docx_dir:#{docx_dir}"
media="#{docx_dir}/word/media"
docxml="#{docx_dir}/word/document.xml"
relsxml="#{docx_dir}/word/_rels/document.xml.rels"
media_xml_dir = "/tmp/mtef/media"
mtef_xml_dir = "/tmp/mtef"
# Convert all Mathtypes into MTEF-XML
mt = false
mtObject = {}
Dir.foreach(media) do |filename|
  fname = filename.gsub(/[.]wmf$/,"")
  if filename.end_with?(".wmf")
    binaryFile = "#{media}/#{filename}"
    if File.readlines(binaryFile).any?{|l|l['MathType']}
      mt = true
      xml = Mathtype::Converter.new(binaryFile).to_xml
      if not (Dir.exists?(mtef_xml_dir))
        Dir.mkdir(mtef_xml_dir)
      end
      if not (Dir.exists?(media_xml_dir))
        Dir.mkdir(media_xml_dir)
      end
      mtef_xml = "#{media_xml_dir}/#{fname}.xml"
      #puts fname
      mtObject[fname] = "#{xml}"
      File.open(mtef_xml, 'w') { |file| file.write(xml) }
    end
  end
end

#puts mtObject.keys()
#Get target for id
#you run this script only if there is Mathtype
if mt then
  rxml = Nokogiri.XML(File.open(relsxml, 'r'))
  rxml.remove_namespaces!
  rels = {}
  rxml.xpath("//Relationship").each do |item|
    id = item["Id"]
    target = item["Target"].gsub(/media\//,"")
    #puts "#{id},#{target}"
    rels[id] = target
  end
  doc = Nokogiri.XML(File.open(docxml, 'r'))
  doc.search("//v:imagedata","v" => "urn:schemas-microsoft-com:vml").each do |object|
    id = object["r:id"]
    target = rels[id].gsub(/[.]wmf$/,"")
    #puts "id:#{id}"
    #puts mtObject[target]
    object.children = mtObject[target].gsub(/<\?[^<>]+>/,"")
    fname = "/tmp/mtef/#{rels[id]}"
  end
  puts doc.to_xml
  
  
  #document.xml:<o:OLEObject Type="Embed" ProgID="Equation.DSMT4" ShapeID="_x0000_i1079" DrawAspect="Content" ObjectID="_1715599855" r:id="rId8"/>
  #_rels/document.xml.rels:<Relationship Id="rId21" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image8.wmf"/>

end
