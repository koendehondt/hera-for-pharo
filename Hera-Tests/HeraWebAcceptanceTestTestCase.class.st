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
	"Compare selectors, because step methods are wrapped when the code coverage is measured on CI."

	self
		assert: ((subject stepMethodsForStepDescription: 'I press the enter key') collect: [ :each | each selector ])
		equals: #( #stepIPress: ).
	self
		assert: ((subject stepMethodsForStepDescription: 'I press the "Save" button') collect: [ :each | each selector ])
		equals: #( #stepIPressButton: )
]
