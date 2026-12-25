Class {
	#name : 'HeraSyntaxTheme',
	#superclass : 'Object',
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'accessing' }
HeraSyntaxTheme >> commentColor [

	^ Color fromHexString: '8B949E'
]

{ #category : 'accessing' }
HeraSyntaxTheme >> docStringColor [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> keywordColor [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> stepKeywordColor [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> stringArgumentColor [
	"The color of quoted string arguments in steps. By default, they have the same color as titles."

	^ self titleColor
]

{ #category : 'accessing' }
HeraSyntaxTheme >> tableColor [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> tagColor [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> titleColor [

	self subclassResponsibility
]
