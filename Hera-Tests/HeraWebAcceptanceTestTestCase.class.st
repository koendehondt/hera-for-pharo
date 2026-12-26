Class {
	#name : 'HeraWebAcceptanceTestTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Core',
	#package : 'Hera-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
HeraWebAcceptanceTestTestCase >> describedClass [

	^ HeraWebAcceptanceTest
]

{ #category : 'tests' }
HeraWebAcceptanceTestTestCase >> testPressSteps [

	self
		assert: (subject stepMethodsForStepDescription: 'I press the enter key')
		equals: { HeraWebAcceptanceTest >> #stepIPress: }.
	self
		assert: (subject stepMethodsForStepDescription: 'I press the "Save" button')
		equals: { HeraWebAcceptanceTest >> #stepIPressButton: }
]
