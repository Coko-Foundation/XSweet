#!/usr/bin/ruby
#injecting mtef-xml into document.xml (unzipped from docx)
require 'mathtype'
require 'nokogiri'
#puts "injecting MathType-MTEF-XML into document.xml"
docx_dir=ARGV[0]
media="#{docx_dir}/word/media"
docxml="#{docx_dir}/word/document.xml"
relsxml="#{docx_dir}/word/_rels/document.xml.rels"
# Convert all Mathtypes into MTEF-XML
mt = false
mtObject = {}
if Dir.exists?(media)
  Dir.foreach(media) do |filename|
    fname = filename.gsub(/[.]wmf$/,"")
    if filename.end_with?(".wmf")
      binaryFile = "#{media}/#{filename}"
      if File.readlines(binaryFile).any?{|l|l['MathType']}
        mt = true
        xml = Mathtype::Converter.new(binaryFile).to_xml
        mtObject[fname] = "#{xml}"
      end
    end
  end
end

doc = Nokogiri.XML(File.open(docxml, 'r'))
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
  doc.search("//v:imagedata","v" => "urn:schemas-microsoft-com:vml").each do |object|
    id = object["r:id"]
    target = rels[id].gsub(/[.]wmf$/,"")
    #puts "id:#{id}"
    #puts mtObject[target]
    object.children = mtObject[target].gsub(/<\?[^<>]+>/,"")
  end
end
puts doc.to_xml  
