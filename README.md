# XSweet - Handle Track Changes
The objective is to add the functionality to retain the track changes recorded in MS Office Word Open XML documents.

> **Note:** Please refer to [issue 162](https://gitlab.coko.foundation/XSweet/XSweet/issues/162) on Track Changes documented by  [Alex Theg](https://gitlab.coko.foundation/atheg)

Track changes type:
1.  Character/Text Changes:
		Character insertion and deletion are preserved by "w:ins" and "w:del" tags, these tags also holds the informations such as @id, @author and @date-time which should be retained during the transformation. We will utilize the standard html tags &lt;ins&gt; and &lt;del&gt;  respectively.
		

2. Formatting Changes:
		Formatting changes are recorded in "w:rPrChange",  all the inline and other formattings should be retained during the transformation.  Development for fomatting changes will start once the development on Character changes is completed.

Current Status:

| Type | description | Status |
| ------ | ------ | ------ |
| Character Changes | Insertion or deletion tag <w:ins> and <w:del> should be transformed to native html tags &lt;ins&gt; and &lt;del&gt; tags respectively | Merge Request |



