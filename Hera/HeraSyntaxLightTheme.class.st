"
I color scripts for UI themes with a light background, with the colors of GitHub's light syntax highlighting.
"
Class {
	#name : 'HeraSyntaxLightTheme',
	#superclass : 'HeraSyntaxTheme',
	#category : 'Hera-Generation',
	#package : 'Hera',
	#tag : 'Generation'
}

{ #category : 'accessing' }
HeraSyntaxLightTheme >> docStringColor [

	^ Color fromHexString: '8250DF'
]

{ #category : 'accessing' }
HeraSyntaxLightTheme >> keywordColor [

	^ Color fromHexString: 'CF222E'
]

{ #category : 'accessing' }
HeraSyntaxLightTheme >> stepKeywordColor [

	^ Color fromHexString: 'CF222E'
]

{ #category : 'accessing' }
HeraSyntaxLightTheme >> tableColor [

	^ Color fromHexString: '8250DF'
]

{ #category : 'accessing' }
HeraSyntaxLightTheme >> tagColor [

	^ Color fromHexString: '116329'
]

{ #category : 'accessing' }
HeraSyntaxLightTheme >> titleColor [

	^ Color fromHexString: '0A3069'
]
