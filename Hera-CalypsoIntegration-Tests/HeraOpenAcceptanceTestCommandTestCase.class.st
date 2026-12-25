Class {
	#name : 'HeraOpenAcceptanceTestCommandTestCase',
	#superclass : 'HeraCalypsoCommandTestCase',
	#category : 'Hera-CalypsoIntegration-Tests',
	#package : 'Hera-CalypsoIntegration-Tests'
}

{ #category : 'running' }
HeraOpenAcceptanceTestCommandTestCase >> describedClass [

	^ HeraOpenAcceptanceTestCommand
]

{ #category : 'helpers' }
HeraOpenAcceptanceTestCommandTestCase >> selectedContext [

	^ self contextOf: ClyFullBrowserClassContext on: HeraAcceptanceTestWithPassForTesting
]

{ #category : 'tests' }
HeraOpenAcceptanceTestCommandTestCase >> testCanBeExecutedInContext [

	self assert: (HeraOpenAcceptanceTestCommand canBeExecutedInContext: self selectedContext).
	self deny: (HeraOpenAcceptanceTestCommand canBeExecutedInContext: (self contextOf: ClyFullBrowserClassContext on: Object))
]
