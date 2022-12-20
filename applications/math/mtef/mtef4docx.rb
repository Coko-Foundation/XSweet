#!/usr/bin/ruby
#injecting mtef-xml into document.xml (unzipped from docx)
require 'mathtype'
require 'saxon-xslt'
puts "injecting MathType-MTEF-XML into document.xml"
docx_dir=ARGV[0]
media="#{docx_dir}/word/media"
#Convert all Mathtypes into MTEF-XML
mt = false
mtarr = {}
Dir.foreach(media) do |filename|
  if filename.end_with?(".wmf")
    binaryFile = "#{media}/#{filename}"
    if File.readlines(binaryFile).any?{|l|l['MathType']}
      mt = true
      xml = Mathtype::Converter.new(binaryFile).to_xml
      mtarr[":#{filename}"] = xml
    end
  end
end

mt = true
#Push MTEF-XML into document.xml
#you run this script only if there is Mathtype
if mt then
  transformer = Saxon.XSLT(File.open('mtef4docx.xsl'))
  input = Saxon.XML(File.open("#{ARGV[0]}/word/document.xml"))
  output = transformer.transform(input)
end
