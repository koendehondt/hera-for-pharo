Class {
	#name : 'HeraTextStylerTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-UI-Tests-Feature Browser',
	#package : 'Hera-UI-Tests',
	#tag : 'Feature Browser'
}

{ #category : 'helpers' }
HeraTextStylerTestCase >> colorOf: aSubstring in: aText [
	"Answer nil when the substring has no color."

	| attributes |
	attributes := aText attributesAt: (aText asString indexOfSubCollection: aSubstring).
	^ attributes detect: [ :each | each isKindOf: TextColor ] ifFound: [ :each | each color ] ifNone: [ nil ]
]

{ #category : 'running' }
HeraTextStylerTestCase >> describedClass [

	^ HeraTextStyler
]

{ #category : 'helpers' }
HeraTextStylerTestCase >> exampleFeatures [

	| examples commentExamples |
	examples := HeraAcceptanceTestExamplesForTesting new.
	commentExamples := HeraAcceptanceTestWithCommentsForTesting new.
	^ {
		examples featureWithBackground.
		examples featureWithDescriptionInBackground.
		examples featureWithDataTable.
		examples featureWithDocString.
		examples featureWithEmptyDocString.
		examples featureWithRules.
		examples featureWithScenarioOutline.
		examples featureWithStarSteps.
		examples featureWithTags.
		commentExamples featureWithComments.
		commentExamples featureWithCommentsInBackground.
		commentExamples featureWithCommentsInData.
		HeraAcceptanceTestWithPassForTesting new signingInFeature }
]

{ #category : 'helpers' }
HeraTextStylerTestCase >> styled: aString [

	| text |
	text := aString asText.
	subject styledTextFor: text.
	^ text
]

{ #category : 'tests' }
HeraTextStylerTestCase >> testIncompleteScripts [
	"While the user is typing, the script is incomplete. The characters must never change."

	self exampleFeatures do: [ :each | | script |
		script := each richScript asString.
		0 to: script size do: [ :size | | incompleteScript |
			incompleteScript := script first: size.
			self assert: (self styled: incompleteScript) asString equals: incompleteScript ] ]
]

{ #category : 'tests' }
HeraTextStylerTestCase >> testInvalidScript [

	| text |
	text := self styled: 'Given "John" signs in'.
	self assert: (self colorOf: 'Given' in: text) equals: Hera settings syntaxTheme stepKeywordColor.
	self assert: (self colorOf: '"John"' in: text) equals: Hera settings syntaxTheme stringArgumentColor.
	self assert: (self colorOf: 'signs' in: text) isNil
]

{ #category : 'tests' }
HeraTextStylerTestCase >> testOldStylesAreRemoved [

	| text |
	text := 'Nothing special' asText.
	text makeColor: Color red from: 1 to: 7.
	text makeBoldFrom: 1 to: 7.
	subject styledTextFor: text.
	self assert: (text attributesAt: 1) isEmpty
]

{ #category : 'tests' }
HeraTextStylerTestCase >> testSameStylesAsGeneratedScript [

	self exampleFeatures do: [ :each | | generatedScript |
		generatedScript := each richScript.
		self
			assert: (self visibleStylesOf: (self styled: generatedScript asString))
			equals: (self visibleStylesOf: generatedScript) ]
]

{ #category : 'tests' }
HeraTextStylerTestCase >> testTitleStartingWithStepKeyword [

	| text |
	text := self styled: 'Scenario: Given up'.
	self assert: (self colorOf: 'Given' in: text) equals: Hera settings syntaxTheme titleColor
]

{ #category : 'helpers' }
HeraTextStylerTestCase >> visibleStylesOf: aText [
	"Answer the color and the boldness of each character. White space is ignored, because its color is not visible."

	^ (1 to: aText size) collect: [ :index |
		(aText at: index) isSeparator
			ifTrue: [ nil ]
			ifFalse: [ ((aText attributesAt: index) select: [ :each | (each isKindOf: TextColor) or: [ each = TextEmphasis bold ] ]) asSet ] ]
]
