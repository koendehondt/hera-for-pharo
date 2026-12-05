"
I color scripts for UI themes with a dark background, with the colors of GitHub's dark syntax highlighting.
"
Class {
	#name : 'HeraSyntaxDarkTheme',
	#superclass : 'HeraSyntaxTheme',
	#category : 'Hera-Generation',
	#package : 'Hera',
	#tag : 'Generation'
}

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> docStringColor [

	^ Color fromHexString: 'D2A8FF'
]

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> keywordColor [

	^ Color fromHexString: 'FF7B72'
]

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> stepKeywordColor [

	^ Color fromHexString: 'FF7B72'
]

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> tableColor [

	^ Color fromHexString: 'D2A8FF'
]

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> tagColor [

	^ Color fromHexString: '7EE787'
]

{ #category : 'accessing' }
HeraSyntaxDarkTheme >> titleColor [

	^ Color fromHexString: 'A5D6FF'
]
