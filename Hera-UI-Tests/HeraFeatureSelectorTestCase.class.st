Class {
	#name : 'HeraFeatureSelectorTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-UI-Tests-Feature Browser',
	#package : 'Hera-UI-Tests',
	#tag : 'Feature Browser'
}

{ #category : 'running' }
HeraFeatureSelectorTestCase >> describedClass [

	^ HeraFeatureSelector
]

{ #category : 'private' }
HeraFeatureSelectorTestCase >> fillInTags: aString [

	(subject heraPresenterAt: 'Tags' ifAbsent: [ self fail ]) text: aString
]

{ #category : 'running' }
HeraFeatureSelectorTestCase >> setUp [

	super setUp.
	subject open
]

{ #category : 'running' }
HeraFeatureSelectorTestCase >> tearDown [

	subject ifNotNil: [ subject window close].
	super tearDown
]

{ #category : 'tests' }
HeraFeatureSelectorTestCase >> testButtonEnablementForModel [

	| featureMethodItem |
	subject setupAfterOpening.
	featureMethodItem := HeraFeatureMethodItem new
		acceptanceTestClass: HeraAcceptanceTestWithPassForTesting;
		featureMethodSelector: #signingInFeature.
	subject selectPaths: #(#(1)).
	self assert: subject isRunSelectedFeaturesButtonEnabled.
	self assert: subject isStepSelectedFeaturesButtonEnabled.
	self assert: subject isDebugSelectedFeaturesButtonEnabled.
	self assert: subject isRunAllFeaturesButtonEnabled
]

{ #category : 'tests' }
HeraFeatureSelectorTestCase >> testInitialButtonEnablement [

	subject setupAfterOpening.
	self deny: subject isRunSelectedFeaturesButtonEnabled.
	self deny: subject isStepSelectedFeaturesButtonEnabled.
	self deny: subject isDebugSelectedFeaturesButtonEnabled.
	self assert: subject isRunAllFeaturesButtonEnabled
]

{ #category : 'tests' }
HeraFeatureSelectorTestCase >> testInvalidTagExpressionDoesNotOpenRunner [

	| application selector |
	application := HeraApplicationForTesting new.
	selector := HeraFeatureSelector newApplication: application.
	(selector heraPresenterAt: 'Tags' ifAbsent: [ self fail ]) text: 'not'.
	selector
		runAllFeatures;
		runSelectedFeatures;
		stepSelectedFeatures;
		debugSelectedFeatures.
	self assert: application windows isEmpty.
	self assert: application informedMessages size equals: 4.
	self
		assert: application informedMessages first
		equals: 'The tag expression is not valid. A tag is expected at the end of the tag expression.'
]

{ #category : 'tests' }
HeraFeatureSelectorTestCase >> testScenarioFilterWithTagExpression [

	| filter |
	self fillInTags: '@smoke and not @slow'.
	filter := subject scenarioFilter.
	self assert: (filter selects: (HeraScenario new tags: #( #smoke ))).
	self deny: (filter selects: (HeraScenario new tags: #( #smoke #slow )))
]

{ #category : 'tests' }
HeraFeatureSelectorTestCase >> testScenarioFilterWithoutTags [

	self assert: (subject scenarioFilter isMemberOf: HeraNoFilter).
	self fillInTags: '  '.
	self assert: (subject scenarioFilter isMemberOf: HeraNoFilter)
]
