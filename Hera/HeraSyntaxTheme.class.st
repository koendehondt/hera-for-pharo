"
I am the abstract syntax coloring theme of the script generator (`HeraScriptGenerator`).
My subclasses answer the color of each kind of script element. `HeraSettings>>#syntaxTheme` picks the subclass that matches the background of the active Pharo UI theme.

The colors are those of GitHub's Primer syntax highlighting (""prettylights""), so scripts look as they do on GitHub.
"
Class {
	#name : 'HeraSyntaxTheme',
	#superclass : 'Object',
	#category : 'Hera-Generation',
	#package : 'Hera',
	#tag : 'Generation'
}

{ #category : 'testing' }
HeraSyntaxTheme class >> isAbstract [

	^ self == HeraSyntaxTheme
]

{ #category : 'accessing' }
HeraSyntaxTheme >> docStringColor [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> keywordColor [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> stepKeywordColor [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> tableColor [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> tagColor [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> titleColor [

	^ self subclassResponsibility
]
