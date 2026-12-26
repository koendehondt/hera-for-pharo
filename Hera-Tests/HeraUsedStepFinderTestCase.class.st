Class {
	#name : 'HeraUsedStepFinderTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Analytics',
	#package : 'Hera-Tests',
	#tag : 'Analytics'
}

{ #category : 'helpers' }
HeraUsedStepFinderTestCase >> acceptanceTestClassWithMethods: anArrayOfMethodSources [

	| class |
	class := HeraAcceptanceTest newAnonymousSubclass.
	anArrayOfMethodSources do: [ :each | class compile: each ].
	^ class
]

{ #category : 'running' }
HeraUsedStepFinderTestCase >> describedClass [

	^ HeraUsedStepFinder
]

{ #category : 'tests' }
HeraUsedStepFinderTestCase >> testOverriddenStepIsNotUsed [

	| superclass class |
	superclass := self acceptanceTestClassWithMethods: #(
		'stepIEat: aNumber <heraStepDefinition: #(#When #match ''I eat {int} apples'')>' ).
	class := superclass newAnonymousSubclass.
	class
		compile: 'featureFruit
			<heraFeature: ''Fruit''>
			^ (self feature: ''Fruit'') scenarios: { (self scenario: ''Eating'') when: ''I eat 5 apples'' }';
		compile: 'stepIEat: aNumber <heraStepDefinition: #(#When #match ''I eat {int} apples'')>'.
	subject
		scope: (HeraScope new addClass: class; yourself);
		findUsedSteps.
	self assert: (subject isUsed: class >> #stepIEat:).
	self deny: (subject isUsed: superclass >> #stepIEat:)
]

{ #category : 'tests' }
HeraUsedStepFinderTestCase >> testUsedStepInScenarioOutline [

	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestExamplesForTesting; yourself);
		findUsedSteps.
	self assert: (subject isUsed: HeraAcceptanceTestExamplesForTesting >> #stepIBuy:fruit:)
]

{ #category : 'tests' }
HeraUsedStepFinderTestCase >> testUsedStepOfTrait [

	subject
		scope: (HeraScope new addClass: HeraAcceptanceTestWithTraitForTesting; yourself);
		findUsedSteps.
	self assert: (subject isUsed: HeraAcceptanceTestWithTraitForTesting >> #stepIFillInTheFieldLabeled:)
]

{ #category : 'tests' }
HeraUsedStepFinderTestCase >> testUsedStepsInBackgroundScenarioAndRule [

	| class |
	class := self acceptanceTestClassWithMethods: #(
		'featureFruit
			<heraFeature: ''Fruit''>
			^ (self feature: ''Fruit'')
				background: (self background given: ''I am hungry'');
				scenarios: { (self scenario: ''Eating'') when: ''I eat 5 apples'' };
				rules: { (self rule: ''Paying'')
					scenarios: { (self scenario: ''Buying'') when: ''I pay'' } }'
		'stepIAmHungry <heraStepDefinition: #(#Given ''I am hungry'')>'
		'stepIEat: aNumber <heraStepDefinition: #(#When #match ''I eat {int} apples'')>'
		'stepIPay <heraStepDefinition: #(#When ''I pay'')>'
		'stepISleep <heraStepDefinition: #(#When ''I sleep'')>' ).
	self assert: (self unusedStepSelectorsOf: class) equals: #( #stepISleep )
]

{ #category : 'helpers' }
HeraUsedStepFinderTestCase >> unusedStepSelectorsOf: aClass [

	subject
		scope: (HeraScope new addClass: aClass; yourself);
		findUsedSteps.
	^ ((aClass stepMethods reject: [ :each | subject isUsed: each ]) collect: [ :each | each selector ] as: Array) sorted
]
