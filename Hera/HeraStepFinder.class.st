Class {
	#name : 'HeraStepFinder',
	#superclass : 'Object',
	#instVars : [
		'scope',
		'stepMethodItem',
		'references'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

{ #category : 'finding/searching' }
HeraStepFinder >> collectReferencesTo: aStepMethod [

	| bag |
	bag := Bag new.
	self scope acceptanceTestClasses do: [ :eachClass |
		eachClass features do: [ :eachAcceptanceTest | | count |
			count := self countReferencesTo: aStepMethod in: eachAcceptanceTest.
			count > 0 ifTrue: [
				bag
					add: (HeraFeatureMethodItem new
						acceptanceTestClass: eachClass;
						featureMethodSelector: eachAcceptanceTest featureSelector)
					withOccurrences: count ] ] ].
	^ bag
]

{ #category : 'finding/searching' }
HeraStepFinder >> countReferencesTo: aStepMethod in: anAcceptanceTest [

	| featureAstNode |
	featureAstNode := HeraParser new
		initializeParserWith: anAcceptanceTest feature script;
		parseFeature.
	featureAstNode ifNil: [ ^ 0 ].
	^ (HeraStepReferenceCollector new
		acceptanceTest: anAcceptanceTest;
		stepMethod: aStepMethod;
		stepNodesIn: featureAstNode) size
]

{ #category : 'finding/searching' }
HeraStepFinder >> findReferences [

	references := self collectReferencesTo: stepMethodItem stepMethod
]

{ #category : 'testing' }
HeraStepFinder >> hasReferences [

	^ references isNotEmpty
]

{ #category : 'accessing' }
HeraStepFinder >> references [

	^ references
]

{ #category : 'accessing' }
HeraStepFinder >> scope [

	^ scope
]

{ #category : 'accessing' }
HeraStepFinder >> scope: aScope [

	scope := aScope
]

{ #category : 'accessing' }
HeraStepFinder >> stepMethodItem [

	^ stepMethodItem
]

{ #category : 'accessing' }
HeraStepFinder >> stepMethodItem: aStepMethodItem [

	stepMethodItem := aStepMethodItem
]
