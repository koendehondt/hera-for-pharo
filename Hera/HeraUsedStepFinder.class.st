"
I find the step definitions that are used by the features in a scope. #findUsedSteps parses all features once. After that, #isUsed: answers quickly.

A step definition is used when it can run for a step. An overridden step definition is not used. All matching step definitions of an ambiguous step are used.
"
Class {
	#name : 'HeraUsedStepFinder',
	#superclass : 'Object',
	#instVars : [
		'scope',
		'usedStepKeys'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
HeraUsedStepFinder >> findUsedSteps [

	usedStepKeys := Set new.
	scope acceptanceTestClasses do: [ :eachClass |
		eachClass features do: [ :eachAcceptanceTest |
			(self usedStepMethodsOf: eachAcceptanceTest) do: [ :eachStepMethod |
				usedStepKeys add: (self keyFor: eachStepMethod) ] ] ]
]

{ #category : 'initialization' }
HeraUsedStepFinder >> initialize [

	super initialize.
	usedStepKeys := Set new
]

{ #category : 'testing' }
HeraUsedStepFinder >> isUsed: aStepMethod [

	^ usedStepKeys includes: (self keyFor: aStepMethod)
]

{ #category : 'private' }
HeraUsedStepFinder >> keyFor: aStepMethod [
	"Do not use the method itself, because it is replaced when the step is edited."

	| originMethod |
	originMethod := aStepMethod originMethod.
	^ originMethod methodClass -> originMethod selector
]

{ #category : 'accessing' }
HeraUsedStepFinder >> scope: aScope [

	scope := aScope
]

{ #category : 'private' }
HeraUsedStepFinder >> usedStepMethodsOf: anAcceptanceTest [

	| featureAstNode |
	featureAstNode := HeraParser new
		initializeParserWith: anAcceptanceTest feature script;
		parseFeature.
	featureAstNode ifNil: [ ^ #() ].
	^ HeraUsedStepCollector new
		acceptanceTest: anAcceptanceTest;
		usedStepMethodsIn: featureAstNode
]
