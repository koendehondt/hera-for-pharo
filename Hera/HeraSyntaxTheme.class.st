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
HeraSyntaxTheme >> referencedStepBackgroundColor [
	"The background color of the steps in the step references browser. The colors of the syntax theme must be readable on it."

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

{ #category : 'accessing' }
HeraSyntaxTheme >> undefinedStepBackgroundColor [
	"The background color of steps without step definition. The colors of the syntax theme must be readable on it."

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraSyntaxTheme >> undefinedStepIconColor [
	"The color of the icon in the margin of steps without step definition. Answer nil to keep the original color of the icon."

	^ nil
]
