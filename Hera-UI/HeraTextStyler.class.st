"
I color a Gherkin script while the user is typing. I only change text attributes, never the characters.

I use the scanner instead of the parser, because a script is usually incomplete while the user is typing. My colors are the same as the ones of HeraScriptGenerator, which colors the script when it is saved.
"
Class {
	#name : 'HeraTextStyler',
	#superclass : 'Object',
	#instVars : [
		'view'
	],
	#category : 'Hera-UI-Feature Browser',
	#package : 'Hera-UI',
	#tag : 'Feature Browser'
}

{ #category : 'private' }
HeraTextStyler >> color: aColor from: start to: end in: aText [

	aText addAttribute: (TextColor color: aColor) from: start to: (end min: aText size)
]

{ #category : 'private' }
HeraTextStyler >> colorForToken: aToken [
	"Answer nil when the token has no color of its own."

	(self isSectionKeyword: aToken) ifTrue: [ ^ self syntaxTheme keywordColor ].
	aToken isStepToken ifTrue: [ ^ self syntaxTheme stepKeywordColor ].
	aToken isTagToken ifTrue: [ ^ self syntaxTheme tagColor ].
	aToken isCommentToken ifTrue: [ ^ self syntaxTheme commentColor ].
	aToken isDocStringToken ifTrue: [ ^ self syntaxTheme docStringColor ].
	(aToken isDataTableToken or: [ aToken isDataTreeToken ]) ifTrue: [ ^ self syntaxTheme tableColor ].
	^ nil
]

{ #category : 'testing' }
HeraTextStyler >> isSectionKeyword: aToken [

	^ (self isTitleExpectedAfter: aToken) or: [ aToken isBackgroundToken or: [ aToken isExamplesToken ] ]
]

{ #category : 'testing' }
HeraTextStyler >> isTitleExpectedAfter: aToken [
	"The text after these keywords is a title, even if it starts with another keyword, like in 'Scenario: Given up'."

	aToken ifNil: [ ^ false ].
	^ aToken isFeatureToken or: [ aToken isRuleToken or: [ aToken isScenarioToken or: [ aToken isScenarioOutlineToken ] ] ]
]

{ #category : 'private' }
HeraTextStyler >> privateStyle: aText [

	| scanner token previousToken |
	self removeStylesFrom: aText.
	scanner := HeraScanner on: aText asString readStream.
	[
		token := (self isTitleExpectedAfter: previousToken)
			ifTrue: [ scanner tryScanTextToken ]
			ifFalse: [ scanner scanToken ].
		token isEndOfFileToken ] whileFalse: [
			self styleToken: token after: previousToken in: aText.
			previousToken := token ]
]

{ #category : 'private' }
HeraTextStyler >> removeStylesFrom: aText [
	"Keep the other attributes, like the font."

	aText
		removeAttributesThat: [ :each | (each isKindOf: TextColor) or: [ each isKindOf: TextEmphasis ] ]
		replaceAttributesThat: [ :each | false ]
		by: [ :each | each ]
]

{ #category : 'styling' }
HeraTextStyler >> style: aText [
	"Style a copy, and let the view take over its attributes."

	| text |
	aText ifEmpty: [ ^ self ].
	text := aText copy.
	self privateStyle: text.
	view ifNotNil: [ :stylerView | stylerView stylerStyled: text ]
]

{ #category : 'private' }
HeraTextStyler >> styleTextToken: aTextToken after: previousToken in: aText [

	previousToken ifNil: [ ^ self ].
	(self isTitleExpectedAfter: previousToken) ifTrue: [
		^ self color: self syntaxTheme titleColor from: aTextToken start to: aTextToken end in: aText ].
	previousToken isStepToken ifFalse: [ ^ self ].
	(HeraScriptGenerator stringArgumentRangesIn: aTextToken text) do: [ :range | | offset |
		offset := aTextToken start - 1.
		self color: self syntaxTheme stringArgumentColor from: offset + range first to: offset + range last in: aText ]
]

{ #category : 'private' }
HeraTextStyler >> styleToken: aToken after: previousToken in: aText [

	aToken isTextToken ifTrue: [ ^ self styleTextToken: aToken after: previousToken in: aText ].
	(self isSectionKeyword: aToken) ifTrue: [
		aText addAttribute: TextEmphasis bold from: aToken start to: aToken end ].
	(self colorForToken: aToken) ifNotNil: [ :color |
		self color: color from: aToken start to: aToken end in: aText ]
]

{ #category : 'styling' }
HeraTextStyler >> styledTextFor: aText [

	^ self privateStyle: aText
]

{ #category : 'accessing' }
HeraTextStyler >> syntaxTheme [

	^ Hera settings syntaxTheme
]

{ #category : 'accessing' }
HeraTextStyler >> view: aView [
	"The view is the decorator of the text area. It receives the styled copy of the text."

	view := aView
]
