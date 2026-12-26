Class {
	#name : 'HeraExecutableStep',
	#superclass : 'Object',
	#instVars : [
		'stepMethod',
		'acceptanceTest',
		'arguments'
	],
	#category : 'Hera-Step definitions',
	#package : 'Hera',
	#tag : 'Step definitions'
}

{ #category : 'accessing' }
HeraExecutableStep >> acceptanceTest: anAcceptanceTest [

	acceptanceTest := anAcceptanceTest
]

{ #category : 'accessing' }
HeraExecutableStep >> arguments: anArray [

	arguments := anArray
]

{ #category : 'testing' }
HeraExecutableStep >> isDefinedBy: aStepMethod [
	"Compare the classes and the selectors, because the methods differ when the step method comes from a trait or has been recompiled."

	| ownOrigin otherOrigin |
	ownOrigin := stepMethod originMethod.
	otherOrigin := aStepMethod originMethod.
	^ ownOrigin methodClass = otherOrigin methodClass and: [ ownOrigin selector = otherOrigin selector ]
]

{ #category : 'running' }
HeraExecutableStep >> run [

	self subclassResponsibility
]

{ #category : 'accessing' }
HeraExecutableStep >> stepMethod [

	^ stepMethod
]

{ #category : 'accessing' }
HeraExecutableStep >> stepMethod: aCompiledMethod [

	stepMethod := aCompiledMethod
]
