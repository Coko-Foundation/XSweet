#!/usr/bin/ruby
#For container application's docker files should have commands to install `ruby` and `mathtype gem`
require 'mathtype'
puts "Converting binary to mtef xml ..."
texInToHtml=ARGV[3]
mtef2tex=ARGV[2]

saxonjarpath = ARGV[1]

binaryWmfPath=ARGV[0] + "/word/media"
outXMLDir=ARGV[0] + "/word/media/mtefxml/"
outTEXDir=ARGV[0] + "/word/media/"


if not (Dir.exists?(outXMLDir))
    Dir.mkdir(outXMLDir)
end
if not (Dir.exists?(outTEXDir))
    Dir.mkdir(outTEXDir)
end


#This will slow down the xsweet conversion pipeline depending on the number of wmf files.

#Here each wmf files in media folder is converted to mtef xml and saved in new `mtefxml` folder
Dir.foreach(binaryWmfPath) do |filename|
    if filename.end_with?(".wmf")
        binaryFile = "#{binaryWmfPath}/#{filename}"
        if File.readlines(binaryFile).any?{|l|l['MathType']}        
            texFile = "#{outXMLDir}/#{filename.sub! '.wmf' , '.xml'}"
            xml = Mathtype::Converter.new(binaryFile).to_xml
            File.open(texFile, 'w') { |file| file.write(xml) }
        end
    end
end

#Instead of parsing each file in a loop saxon has feature to convert all the xml files in in mtefxml in folder to latex files
#Folder converion makes it efficient eg $java -jar saxon.jar -s:source_folder -o:destination_folder.
saxonHE = "java -jar #{saxonjarpath}"

%x`#{saxonHE} -xsl:#{mtef2tex} -s:#{outXMLDir} -o:#{outTEXDir}`

puts "   ... Done"
