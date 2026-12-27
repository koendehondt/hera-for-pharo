Class {
	#name : 'HeraScenarioTitleFilterTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Running',
	#package : 'Hera-Tests',
	#tag : 'Running'
}

{ #category : 'running' }
HeraScenarioTitleFilterTestCase >> describedClass [

	^ HeraScenarioTitleFilter
]

{ #category : 'tests' }
HeraScenarioTitleFilterTestCase >> testRejectsScenarioWithDifferentTitle [

	| scenario |
	subject title: 'Unsuccessful signin'.
	scenario := HeraScenario new title: 'Unsuccessful sign-in'.
	self deny: (subject selects: scenario)
]

{ #category : 'tests' }
HeraScenarioTitleFilterTestCase >> testScenarioOutlineWithoutExamples [
	"Without examples, the scenario outline itself is filtered, because there are no scenarios for the examples."

	| scenarioOutline |
	scenarioOutline := HeraScenarioOutline new title: 'Buying <fruit>'; yourself.
	subject title: 'Buying <fruit>'.
	self assert: (subject selects: scenarioOutline).
	subject title: 'Signing in'.
	self deny: (subject selects: scenarioOutline)
]

{ #category : 'tests' }
HeraScenarioTitleFilterTestCase >> testSelectsAllFeatures [

	self assert: (subject selects: HeraFeature new)
]

{ #category : 'tests' }
HeraScenarioTitleFilterTestCase >> testSelectsAllScenariosOfScenarioOutline [
	"The title of the outline selects the scenarios for all examples. The title of one scenario selects only that scenario."

	| scenarios |
	scenarios := (HeraScenarioOutline new
		title: 'Buying <fruit>';
		when: 'I buy <fruit>';
		examples: (HeraDataTable new data: {
			{ 'fruit' } .
			{ 'apples' } .
			{ 'oranges' } });
		yourself) asScenariosWithResolvedParameters.
	subject title: 'Buying <fruit>'.
	self assert: (scenarios collect: [ :each | subject selects: each ]) asArray equals: #( true true ).
	subject title: 'Buying apples'.
	self assert: (scenarios collect: [ :each | subject selects: each ]) asArray equals: #( true false ).
	subject title: 'Buying <vegetable>'.
	self assert: (scenarios collect: [ :each | subject selects: each ]) asArray equals: #( false false )
]

{ #category : 'tests' }
HeraScenarioTitleFilterTestCase >> testSelectsScenarioWithExactTitle [

	| scenario |
	subject title: 'Unsuccessful sign-in'.
	scenario := HeraScenario new title: 'Unsuccessful sign-in'.
	self assert: (subject selects: scenario)
]
