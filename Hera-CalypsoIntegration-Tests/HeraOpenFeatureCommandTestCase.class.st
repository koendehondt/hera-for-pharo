Class {
	#name : 'HeraOpenFeatureCommandTestCase',
	#superclass : 'HeraCalypsoCommandTestCase',
	#category : 'Hera-CalypsoIntegration-Tests',
	#package : 'Hera-CalypsoIntegration-Tests'
}

{ #category : 'running' }
HeraOpenFeatureCommandTestCase >> describedClass [

	^ HeraOpenFeatureCommand
]

{ #category : 'helpers' }
HeraOpenFeatureCommandTestCase >> selectedContext [

	| featureMethod |
	featureMethod := HeraAcceptanceTestWithPassForTesting methods detect: [ :each | each hasPragmaNamed: #heraFeature: ].
	^ self contextOf: ClyFullBrowserMethodContext on: featureMethod
]

{ #category : 'tests' }
HeraOpenFeatureCommandTestCase >> testCanBeExecutedInContext [

	self assert: (HeraOpenFeatureCommand canBeExecutedInContext: self selectedContext).
	self deny: (HeraOpenFeatureCommand canBeExecutedInContext: (self contextOf: ClyFullBrowserMethodContext on: Object >> #printString))
]
