XSweet - XSLT for Pubsweet
Including extraction of document contents from MS Office Open XML into HTML

Wendell Piez for Coko Foundation
From July 2016

See the project Wiki at https://gitlab.coko.foundation/wendell/XSweet/wikis/home for more info.

shellscript-typescript branch:
you must put the xsl sheets from the typescript repo into a ```lib/typescript``` folder, so these scripts can find them

unzip docx files by replacing the extension with .zip and extracting

run the scripts from their ```shell-scripts``` directory

scripts take 2 arguments:

1. The path of the folder that contains the unzipped docx folders
2. The name of the specific folder for the docx you are converting

example:
```
sh 1Extract.sh /Users/atheg/Desktop/docxfs/0DEMO/1/berry b01_Chapter1
```

scripts output into ```XSweet/outputs``` folder
