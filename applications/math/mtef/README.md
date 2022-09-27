# XSLT scripts for converting MTEF MathType Equations XML format to OMML (Microsoft XML format for Math Equations) or LaTeX

Steps for running script (Linux):

1. `gem install mathtype`
2. `./mt2xml.rb test/280.bin|java -jar saxonica/saxon.jar -xsl:mtef2omml.xsl -s:-`
2. `./mt2xml.rb test/280.bin|java -jar saxonica/saxon.jar -xsl:mtef2tex.xsl -s:-`

To convert all files in `word/media` folder containing MathType OLEs use the shell script:

```
./mt2tex.sh word/media
```

or you can also use the ruby script:
```
./mtef2tex.rb path-to-DOCXML/word/media SAXON-JAR-PATH OUT-DIR
```


* `execute_chain.sh` is added for reference purpose to build a docker container with the necessary changes in this script
* One must add `ruby` and  `RUN gem install mathtype --user-install` to the Dockerfile to build the docker container to run 

to do the same.
