Class {
	#name : 'HeraAcceptanceTestTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Core',
	#package : 'Hera-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
HeraAcceptanceTestTestCase >> describedClass [

	^ HeraAcceptanceTest
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testAsRunnerScope [

	| runnerScope |
	subject featureSelector: #featureSomething.
	runnerScope := subject asRunnerScope.
	self assert: runnerScope acceptanceTests equals: { subject }
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testClassFeatureMethods [

	| featureMethods |
	featureMethods := HeraAcceptanceTestWithPassForTesting featureMethods sorted: [ :some :other | some selector < other selector ].
	self assert: featureMethods equals: { 
		HeraAcceptanceTestWithPassForTesting >> #signingInFeature . 
		HeraAcceptanceTestWithPassForTesting >> #signingOutFeature }
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testClassFeatures [

	| features |
	features := HeraAcceptanceTestWithPassForTesting features sorted: [ :some :other | some featureSelector < other featureSelector ].
	self assert: features size equals: 2.
	self assert: features first class equals: HeraAcceptanceTestWithPassForTesting.
	self assert: features first featureSelector equals: #signingInFeature.
	self assert: features second class equals: HeraAcceptanceTestWithPassForTesting.
	self assert: features second featureSelector equals: #signingOutFeature
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testCopyForRunning [

	| copy |
	subject := HeraRunnerAcceptanceTest selector: #featureScenariosRunInIsolation.
	subject instanceVariable: 1234.
	copy := subject copyForRunning.
	self assert: copy class equals: subject class.
	self assert: copy instanceVariable isNil
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslBackground [

	| background |
	background := subject background.
	self assert: (background isMemberOf: HeraBackground).
	self assert: background steps equals: OrderedCollection new
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslDataComment [

	self assert: (subject dataComment: 'A comment') equals: (HeraDataComment new text: 'A comment')
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslDataTable [

	| dataTableArgument |
	dataTableArgument := subject dataTable: { { 'x' . 'y' } . { '10' . '20' } }.
	self assert: dataTableArgument equals: (HeraDataTable new data: { { 'x' . 'y' } . { '10' . '20' } })
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslDocString [

	| dataTableArgument |
	dataTableArgument := subject docString: { 'Line 1' . 'Line 2' }.
	self assert: dataTableArgument equals: (HeraDocString new lines: { 'Line 1' . 'Line 2' })
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslFeature [

	| feature |
	feature := subject feature: 'Employee management'.
	self assert: (feature isMemberOf: HeraFeature).
	self assert: feature title equals: 'Employee management'.
	self assert: feature tags equals: #().
	self assert: feature description equals: #().
	self assert: feature background isNil.
	self assert: feature scenarios equals: #()
]

{ #category : 'tests - dsl' }
HeraAcceptanceTestTestCase >> testDslScenario [

	| scenario |
	scenario := subject scenario: 'Increasing salaries'.
	self assert: (scenario isMemberOf: HeraScenario).
	self assert: scenario title equals: 'Increasing salaries'.
	self assert: scenario tags equals: #().
	self assert: scenario description equals: #().
	self assert: scenario steps equals: OrderedCollection new
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testFeatureMethods [
	
	| featureMethods |
	self assert: subject featureMethods equals: #().

	featureMethods := HeraAcceptanceTestWithPassForTesting new featureMethods sorted: [ :some :other | some selector < other selector ].
	self assert: featureMethods equals: { 
		HeraAcceptanceTestWithPassForTesting >> #signingInFeature . 
		HeraAcceptanceTestWithPassForTesting >> #signingOutFeature }
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testHash [

	self assert: (HeraAcceptanceTestWithPassForTesting selector: #signingOut) hash equals:  (HeraAcceptanceTestWithPassForTesting selector: #signingOut) hash.
	self deny: (HeraAcceptanceTestWithPassForTesting selector: #signingOut) hash equals:  (HeraAcceptanceTestWithPassForTesting selector: #signingIn) hash
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testIsEqual [

	self assert: (HeraAcceptanceTestWithPassForTesting selector: #signingOut) equals:  (HeraAcceptanceTestWithPassForTesting selector: #signingOut).
	self deny: (HeraAcceptanceTestWithPassForTesting selector: #signingOut) equals:  (HeraAcceptanceTestWithPassForTesting selector: #signingIn).
	self deny: (HeraAcceptanceTestWithFailureForTesting selector: #signingOut) equals:  (HeraAcceptanceTestWithPassForTesting selector: #signingIn)
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testIsForTestingHera [

	self deny: self describedClass isForTestingHera
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testIsHeraExample [

	self deny: self describedClass isHeraExample
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testIsStepDescriptionDefinedBy [
	"An exact step definition has priority over a step definition with a pattern, like when running the step."

	| class acceptanceTest |
	class := HeraAcceptanceTest newAnonymousSubclass.
	class
		compile: 'stepIPressEnter <heraStepDefinition: #(#When ''I press enter'')>';
		compile: 'stepIPress: aKey <heraStepDefinition: #(#When #match ''I press {}'')>'.
	acceptanceTest := class new.
	self assert: (acceptanceTest isStepDescription: 'I press enter' definedBy: class >> #stepIPressEnter).
	self deny: (acceptanceTest isStepDescription: 'I press enter' definedBy: class >> #stepIPress:).
	self assert: (acceptanceTest isStepDescription: 'I press escape' definedBy: class >> #stepIPress:).
	self deny: (acceptanceTest isStepDescription: 'I release enter' definedBy: class >> #stepIPress:)
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testNameInBrowser [

	self assert: self describedClass nameInBrowser equals: 'HeraAcceptanceTest'
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testRegexStringForMatchStepDefinition [

	self assert: (subject regexStringForMatchStepDefinition: 'I fill in the {string} field') equals: 'I fill in the "([^"]+)" field'.
	self assert: (subject regexStringForMatchStepDefinition: 'I fill in the name field') equals: 'I fill in the name field'
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testRunClass [

	self
		assert: HeraAcceptanceTestWithSingleFeatureForTesting run
		equals: 'Running 1 feature.


Feature: With pause step

	Scenario: Successful sign-in
		Given I have credentials to sign in
		When I pause [suppressed]
		When I debug [suppressed]
		When I enter my credentials
		And I press the button to sign in
		Then I see the home page


Total: 1 scenario. Passed: 1. Failed: 0. Error: 0. Duration: 0 seconds.
'
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testStepDebug [

	| stepMethodPragmas pragma |
	stepMethodPragmas := (self describedClass >> #stepDebug) pragmas.
	self assert: stepMethodPragmas size equals: 1.
	pragma := stepMethodPragmas first.
	self assert: pragma selector equals: #heraStepDefinition:.
	self assert: (pragma argumentAt: 1) equals: #(When 'I debug').
	self should: [ subject stepDebug ] raise: Halt
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testStepDefinitionsWithSamePatternInOneClassAreAmbiguous [

	| class |
	class := HeraAcceptanceTest newAnonymousSubclass.
	class
		compile: 'stepIPress: aKey <heraStepDefinition: #(#When #match ''I press {}'')>';
		compile: 'stepIPressKey: aKey <heraStepDefinition: #(#When #match ''I press {}'')>'.
	self
		assert: (class new stepMethodsForStepDescription: 'I press enter')
		equals: { class >> #stepIPress: . class >> #stepIPressKey: }
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testStepMethods [

	| stepMethodSelectors |
	stepMethodSelectors := self describedClass stepMethods collect: [ :each | each selector ] as: SortedCollection.
	self assert: stepMethodSelectors asArray equals: {
		#stepDebug .
		#stepIStartTheStopwatch .
		#stepIStopTheStopwatch .
		#stepTheStopwatchShowsLessThan: }
]

{ #category : 'tests - state' }
HeraAcceptanceTestTestCase >> testStoringAndRetrievingState [

	self assert: (subject stateAt: #something) isNil.
	self assert: (subject stateAt: #something ifAbsent: [ #notFound ]) equals: #notFound.
	subject stateAt: #something put: 'value'.
	self assert: (subject stateAt: #something) equals: 'value'
]

{ #category : 'tests' }
HeraAcceptanceTestTestCase >> testSubclassOverridesStepDefinitionWithPattern [
	"Create several instances, because the order of the step definitions differs between instances."

	#( '#match ''I press {}''' '#regex ''I press (.*)''' ) do: [ :each |
		| source superclass subclass |
		source := 'stepIPress: aKey <heraStepDefinition: #(#When ' , each , ')>'.
		superclass := HeraAcceptanceTest newAnonymousSubclass.
		superclass compile: source.
		subclass := superclass newAnonymousSubclass.
		subclass compile: source.
		20 timesRepeat: [
			self
				assert: (subclass new stepMethodsForStepDescription: 'I press enter')
				equals: { subclass >> #stepIPress: } ].
		self
			assert: (superclass new stepMethodsForStepDescription: 'I press enter')
			equals: { superclass >> #stepIPress: } ]
]
