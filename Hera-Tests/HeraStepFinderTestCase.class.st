Class {
	#name : 'HeraStepFinderTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Analytics',
	#package : 'Hera-Tests',
	#tag : 'Analytics'
}

{ #category : 'helpers' }
HeraStepFinderTestCase >> assertReferencesTo: aStepMethod in: acceptanceTestClasses equal: featureSelectorsAndCounts [
	"Each element of the last argument is an array with an acceptance test class, a feature selector, and the number of references."

	| expectedReferences |
	subject
		scope: (HeraScope new addClasses: acceptanceTestClasses);
		stepMethodItem: (HeraStepMethodItem new stepMethod: aStepMethod);
		findReferences.
	expectedReferences := Bag new.
	featureSelectorsAndCounts do: [ :each |
		expectedReferences
			add: (HeraFeatureMethodItem new acceptanceTestClass: each first; featureMethodSelector: each second)
			withOccurrences: each third ].
	self assert: subject references equals: expectedReferences
]

{ #category : 'running' }
HeraStepFinderTestCase >> describedClass [

	^ HeraStepFinder
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToInheritedStep [

	self
		assertReferencesTo: HeraAcceptanceTest >> #stepTheStopwatchShowsLessThan:
		in: { HeraExamplesAcceptanceTest }
		equal: { { HeraExamplesAcceptanceTest . #featureStopwatch . 1 } }
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepInBackground [

	| expectedReferences |
	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestExamplesForTesting);
		stepMethodItem: (HeraStepMethodItem new stepMethod: HeraAcceptanceTestExamplesForTesting>>#stepAPassword);
		findReferences.
	expectedReferences := Bag
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector: #featureWithDescriptionInBackground)
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector: #featureWithBackground).
	self assert: subject references equals: expectedReferences
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepInRuleBackground [

	| expectedReferences |
	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestExamplesForTesting);
		stepMethodItem: (HeraStepMethodItem new stepMethod: HeraAcceptanceTestExamplesForTesting>>#stepIAmAnAdministrator);
		findReferences.
	expectedReferences := Bag new
		add: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector: #featureWithRules) withOccurrences: 2;
		yourself.
	self assert: subject references equals: expectedReferences
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepInRuleScenario [

	| expectedReferences |
	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestExamplesForTesting);
		stepMethodItem: (HeraStepMethodItem new stepMethod: HeraAcceptanceTestExamplesForTesting>>#stepIAddANewUser);
		findReferences.
	expectedReferences := Bag with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting; featureMethodSelector: #featureWithRules).
	self assert: subject references equals: expectedReferences
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepInScenario [

	| expectedReferences |
	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestExamplesForTesting);
		stepMethodItem: (HeraStepMethodItem new stepMethod: HeraAcceptanceTestExamplesForTesting>>#stepIEnterMyCredentials);
		findReferences.
	expectedReferences := Bag
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector:  #featureWithDescriptionInBackground)
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector:  #featureWithBackground)
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector:  #featureWithPauseStep)
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector:  #featureWithDebugStep)
		with: (HeraFeatureMethodItem new acceptanceTestClass: HeraAcceptanceTestExamplesForTesting ; featureMethodSelector:  #featureWithTwoScenarios).
	self assert: subject references equals: expectedReferences
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepInScenarioOutline [
	"A step in a scenario outline is one reference, regardless of the number of examples."

	self
		assertReferencesTo: HeraAcceptanceTestExamplesForTesting >> #stepIBuy:fruit:
		in: { HeraAcceptanceTestExamplesForTesting }
		equal: {
			{ HeraAcceptanceTestExamplesForTesting . #featureWithScenarioOutline . 1 } .
			{ HeraAcceptanceTestExamplesForTesting . #featureWithScenarioOutlineInRule . 1 } }
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepOfHelper [

	self
		assertReferencesTo: HeraHelperForTesting >> #stepIFillInTheFieldLabeled:
		in: { HeraAcceptanceTestWithHelperForTesting }
		equal: { { HeraAcceptanceTestWithHelperForTesting . #featureSigningInWithEmailAndPassword . 2 } }
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepOfTrait [

	{ HeraWidgetHelperTraitForTesting . HeraAcceptanceTestWithTraitForTesting } do: [ :each |
		self
			assertReferencesTo: each >> #stepIFillInTheFieldLabeled:
			in: { HeraAcceptanceTestWithTraitForTesting }
			equal: { { HeraAcceptanceTestWithTraitForTesting . #featureSigningInWithEmailAndPassword . 2 } } ]
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepWithCucumberExpression [

	self
		assertReferencesTo: HeraAcceptanceTestWithStepArgumentsForTesting >> #stepIFillInTheFieldLabeled:
		in: { HeraAcceptanceTestWithStepArgumentsForTesting }
		equal: { { HeraAcceptanceTestWithStepArgumentsForTesting . #featureSigningInWithEmailAndPassword . 2 } }
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testFindReferencesToStepWithRegularExpression [

	self
		assertReferencesTo: HeraAcceptanceTestWithStepArgumentsForTesting >> #stepIPressTheButtonLabeled:
		in: { HeraAcceptanceTestWithStepArgumentsForTesting }
		equal: { { HeraAcceptanceTestWithStepArgumentsForTesting . #featureSigningInWithEmailAndPassword . 1 } }
]

{ #category : 'tests' }
HeraStepFinderTestCase >> testSameStepDescriptionInOtherClassIsNoReference [

	self
		assertReferencesTo: HeraAcceptanceTestWithStepArgumentsForTesting >> #stepIFillInTheFieldLabeled:
		in: { HeraAcceptanceTestWithHelperForTesting }
		equal: { }
]
