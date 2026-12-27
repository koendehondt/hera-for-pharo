Class {
	#name : 'HeraScenario',
	#superclass : 'HeraScriptElement',
	#instVars : [
		'title',
		'steps',
		'tags',
		'description',
		'inheritedTags',
		'outlineTitle'
	],
	#category : 'Hera-Script elements',
	#package : 'Hera',
	#tag : 'Script elements'
}

{ #category : 'comparing' }
HeraScenario >> = other [

	^ self title = other title
		and: [ self steps = other steps
		and: [ self tags = other tags
		and: [ self description = other description ] ] ]
]

{ #category : 'visiting' }
HeraScenario >> accept: visitor [

	visitor visitScenario: self
]

{ #category : 'dsl' }
HeraScenario >> and: aString [

	steps add: (HeraAndStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> and: aString with: aStructuredArgument [

	| step |
	step := HeraAndStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]

{ #category : 'converting' }
HeraScenario >> asScenariosWithResolvedParameters [

	^ { self }
]

{ #category : 'dsl' }
HeraScenario >> but: aString [

	steps add: (HeraButStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> but: aString with: aStructuredArgument [

	| step |
	step := HeraButStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]

{ #category : 'dsl' }
HeraScenario >> comment: aString [

	steps add: (HeraCommentStep new text: aString)
]

{ #category : 'accessing' }
HeraScenario >> description [

	^ description
]

{ #category : 'accessing' }
HeraScenario >> description: anArrayOfStrings [

	description := anArrayOfStrings
]

{ #category : 'accessing' }
HeraScenario >> descriptionWithResolvedParameters: parametersAndValues [

	^ self description collect: [ :each | each heraParameterFormat: parametersAndValues ]
]

{ #category : 'dsl' }
HeraScenario >> given: aString [

	steps add: (HeraGivenStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> given: aString with: aStructuredArgument [

	| step |
	step := HeraGivenStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]

{ #category : 'accessing' }
HeraScenario >> inheritedTags [

	^ inheritedTags
]

{ #category : 'accessing' }
HeraScenario >> inheritedTags: anArrayOfSymbols [

	inheritedTags := anArrayOfSymbols
]

{ #category : 'initialization' }
HeraScenario >> initialize [

	super initialize.
	tags := #().
	inheritedTags := #().
	description := #().
	steps := OrderedCollection new
]

{ #category : 'accessing' }
HeraScenario >> outlineTitle [
	"Answer the title of the scenario outline, with its parameters, when I am a scenario for one of its examples. Otherwise, answer nil."

	^ outlineTitle
]

{ #category : 'accessing' }
HeraScenario >> outlineTitle: aString [

	outlineTitle := aString
]

{ #category : 'printing' }
HeraScenario >> printOn: aStream [

	aStream
		nextPutAll: 'Scenario: ';
		nextPutAll: title
]

{ #category : 'dsl' }
HeraScenario >> star: aString [

	steps add: (HeraStarStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> star: aString with: aStructuredArgument [

	| step |
	step := HeraStarStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]

{ #category : 'accessing' }
HeraScenario >> steps [

	^ steps
]

{ #category : 'accessing' }
HeraScenario >> steps: anOrderedCollectionOfSteps [

	steps := anOrderedCollectionOfSteps
]

{ #category : 'accessing' }
HeraScenario >> tags [

	^ tags
]

{ #category : 'accessing' }
HeraScenario >> tags: anArrayOfSymbols [

	tags := anArrayOfSymbols
]

{ #category : 'accessing' }
HeraScenario >> tagsWithResolvedParameters: parametersAndValues [

	^ self tags collect: [ :each | (each heraParameterFormat: parametersAndValues) asSymbol ]
]

{ #category : 'dsl' }
HeraScenario >> then: aString [

	steps add: (HeraThenStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> then: aString with: aStructuredArgument [

	| step |
	step := HeraThenStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]

{ #category : 'accessing' }
HeraScenario >> title [

	^ title
]

{ #category : 'accessing' }
HeraScenario >> title: aString [

	title := aString
]

{ #category : 'dsl' }
HeraScenario >> when: aString [

	steps add: (HeraWhenStep new description: aString)
]

{ #category : 'dsl' }
HeraScenario >> when: aString with: aStructuredArgument [

	| step |
	step := HeraWhenStep new
		description: aString;
		argument: aStructuredArgument asStepArgument.
	steps add: step
]
