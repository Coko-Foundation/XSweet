#!/usr/bin/ruby
#injecting mtef-xml into document.xml (unzipped from docx)
require 'mathtype'
require 'saxon-xslt'
puts "injecting Mathtype-MTEF-XML into document.xml"
docx_dir=ARGV[0]

#Convert all Mathtypes into MTEF-XML
mt = false
Dir.foreach(ARGV[0]/word/media) do |filename|
  if filename.end_with?(".wmf")
    binaryFile = "#{ARGV[0]}/#{filename}"
    if File.readlines(binaryFile).any?{|l|l['MathType']}
      mt = true
      xml = Mathtype::Converter.new(binaryFile).to_xml
    end
  end
end

#Push MTEF-XML into document.xml
#you run this script only if there is Mathtype
if mt then
  transformer = Saxon.XSLT(File.open('/path/to/your.xsl'))
  input = Saxon.XML(File.open("#{ARGV[0]}/word/document.xml"))
  output = transformer.transform(input)
end
