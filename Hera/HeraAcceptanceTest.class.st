Class {
	#name : 'HeraAcceptanceTest',
	#superclass : 'Object',
	#traits : 'HeraAssertionTrait + HeraExpectationTrait',
	#classTraits : 'HeraAssertionTrait classTrait + HeraExpectationTrait classTrait',
	#instVars : [
		'featureSelector',
		'exactStepDefinitions',
		'patternStepDefinitions',
		'helpers',
		'state'
	],
	#category : 'Hera-Core',
	#package : 'Hera',
	#tag : 'Core'
}

{ #category : 'accessing' }
HeraAcceptanceTest class >> featureMethods [

	^ self methods select: [ :each | (each pragmaAt: #heraFeature:) isNotNil ]
]

{ #category : 'accessing' }
HeraAcceptanceTest class >> features [

	^ (self featureMethods collect: [ :each | self selector: each selector ])
		asSortedCollection: [ :some :other | some featureSelector <= other featureSelector ]
]

{ #category : 'testing' }
HeraAcceptanceTest class >> isForTestingHera [

	^ false
]

{ #category : 'testing' }
HeraAcceptanceTest class >> isForTestingPharo [

	^ false
]

{ #category : 'testing' }
HeraAcceptanceTest class >> isHeraExample [

	^ false
]

{ #category : 'accessing' }
HeraAcceptanceTest class >> nameInBrowser [

	^ self name asString
]

{ #category : 'running' }
HeraAcceptanceTest class >> run [
	"Run all features in the receiver and answer the run log."

	| reporter scope |
	reporter := HeraTextReporter new.
	scope := HeraScope new addClass: self.
	HeraScriptRunner new
		scope: scope asRunnerScope;
		reporter: reporter;
		suppressPauseAndDebugSteps;
		run.
	^ reporter text string
]

{ #category : 'instance creation' }
HeraAcceptanceTest class >> selector: aFeatureSelectorSymbol [

	^ self new featureSelector: aFeatureSelectorSymbol
]

{ #category : 'accessing' }
HeraAcceptanceTest class >> sortedFeatures [

	^ self features sort: [ :some :other | some featureSelector < other featureSelector ]
]

{ #category : 'accessing' }
HeraAcceptanceTest class >> stepMethods [
	"Answer all compiled methods that represent step definitions,
	 including methods from traits."

	^ self methods select: [ :each | (each pragmaAt: #heraStepDefinition:) isNotNil ]
]

{ #category : 'comparing' }
HeraAcceptanceTest >> = other [

	^ self class = other class and: [ featureSelector = other featureSelector ]
]

{ #category : 'hooks' }
HeraAcceptanceTest >> afterScenario [
	"After scenario hook."
	
	"Default is to do nothing."
]

{ #category : 'private' }
HeraAcceptanceTest >> allAcceptanceTestClassesProvidingStepDefinitions [
	"Answer all classes that provide step definitions for the receiver.
	 Answer the superclasses from the highest superclass downto the receiver's class,
	 so that overriding of step definitions can be achieved."

	| currentClass acceptanceTestSuperclass classes |
	classes := OrderedCollection new.
	currentClass := self class.
	acceptanceTestSuperclass := HeraAcceptanceTest superclass.
	[ currentClass = acceptanceTestSuperclass ] whileFalse: [
		classes add: currentClass.
		currentClass := currentClass superclass ].
	^ classes reverse
]

{ #category : 'accessing' }
HeraAcceptanceTest >> ambiguousStepMethodsFor: aStepAstNode in: aScenarioOutlineAstNode [
	"Answer the step methods for the first example that makes the step ambiguous, or an empty array."

	(self resolvedDescriptionsOf: aStepAstNode in: aScenarioOutlineAstNode) do: [ :each | | stepMethods |
		stepMethods := self stepMethodsForStepDescription: each.
		stepMethods size > 1 ifTrue: [ ^ stepMethods ] ].
	^ #()
]

{ #category : 'converting' }
HeraAcceptanceTest >> asRunnerScope [

	^ HeraRunnerScope with: self
]

{ #category : 'dsl' }
HeraAcceptanceTest >> background [

	^ HeraBackground new
]

{ #category : 'hooks' }
HeraAcceptanceTest >> beforeScenario [
	"Before scenario hook."
	
	"Default is to do nothing."
]

{ #category : 'copying' }
HeraAcceptanceTest >> copyForRunning [

	^ self class selector: featureSelector
]

{ #category : 'dsl' }
HeraAcceptanceTest >> dataComment: aString [
	"Answer a comment for a data table, a data tree, or a doc string."

	^ HeraDataComment new text: aString
]

{ #category : 'dsl' }
HeraAcceptanceTest >> dataTable: anArrayOfArrays [

	^ HeraDataTable new data: anArrayOfArrays
]

{ #category : 'dsl' }
HeraAcceptanceTest >> dataTree: anArrayOfAssociations [

	^ HeraDataTree from: anArrayOfAssociations
]

{ #category : 'dsl' }
HeraAcceptanceTest >> docString: anArrayOfStrings [

	^ HeraDocString new lines: anArrayOfStrings
]

{ #category : 'errors' }
HeraAcceptanceTest >> errorIf: aBoolean description: aStringOrBlock [

	<debuggerCompleteToSender>
	
	aBoolean ifFalse: [ ^ self ].
	self error: aStringOrBlock value
]

{ #category : 'private' }
HeraAcceptanceTest >> executableStepForStepDescription: aString argument: data [

	| dataArgument |
	dataArgument := data ifNil: [ #() ] ifNotNil: [ { data } ].
	exactStepDefinitions at: (HeraExactStepDefinition for: aString) ifPresent: [ :executableStep |
		^ executableStep copy arguments: dataArgument ].
	patternStepDefinitions keysAndValuesDo: [ :stepDefinition :executableStep |
		(stepDefinition match: aString) ifNotNil: [ :arguments |
			^ executableStep copy arguments: (arguments copyWithAll: dataArgument) ] ].
	^ nil
]

{ #category : 'accessing' }
HeraAcceptanceTest >> feature [

	^ self perform: featureSelector
]

{ #category : 'dsl' }
HeraAcceptanceTest >> feature: aTitleString [

	^ HeraFeature new title: aTitleString
]

{ #category : 'accessing' }
HeraAcceptanceTest >> featureMethods [

	^ self class featureMethods
]

{ #category : 'accessing' }
HeraAcceptanceTest >> featureSelector [

	^ featureSelector
]

{ #category : 'initialization' }
HeraAcceptanceTest >> featureSelector: aSymbol [

	featureSelector := aSymbol
]

{ #category : 'comparing' }
HeraAcceptanceTest >> hash [ 

	^ featureSelector hash
]

{ #category : 'helpers' }
HeraAcceptanceTest >> humanReadableElapsed: elapsed [

	| truncated |
	truncated := elapsed < (Duration seconds: 1)
		ifTrue: [ elapsed truncateTo: (Duration milliSeconds: 1) ]
		ifFalse: [ elapsed truncateTo: (Duration seconds: 1) ].
	^ truncated humanReadablePrintString
]

{ #category : 'initialization' }
HeraAcceptanceTest >> initialize [

	super initialize.
	state := HeraState new.
	exactStepDefinitions := Dictionary new.
	patternStepDefinitions := Dictionary new.
	helpers := OrderedCollection new.
	self registerHelpers.
	self initializeStepDefinitions
]

{ #category : 'initialization' }
HeraAcceptanceTest >> initializeStepDefinitions [

	self allAcceptanceTestClassesProvidingStepDefinitions do: [ :eachClass |
		eachClass stepMethods do: [ :eachStepMethod | | executableStep |
			executableStep := HeraExecutableAcceptanceTestStep new
				acceptanceTest: self;
				stepMethod: eachStepMethod.
			self registerExecutableStep: executableStep forStepMethod: eachStepMethod ] ].
	helpers do: [ :eachHelper |
		eachHelper class stepMethods do: [ :eachStepMethod | | executableStep |
			executableStep := HeraExecutableHelperStep new
				acceptanceTest: self;
				helper: eachHelper;
				stepMethod: eachStepMethod.
						self registerExecutableStep: executableStep forStepMethod: eachStepMethod ] ].
]

{ #category : 'testing' }
HeraAcceptanceTest >> isStep: aStepAstNode in: aScenarioOutlineAstNode definedBy: aStepMethod [
	"A step in a scenario outline can have parameters. It is defined by the step method if that holds for at least one of the examples."

	^ (self resolvedDescriptionsOf: aStepAstNode in: aScenarioOutlineAstNode) anySatisfy: [ :each |
		self isStepDescription: each definedBy: aStepMethod ]
]

{ #category : 'testing' }
HeraAcceptanceTest >> isStepDescription: aString definedBy: aStepMethod [
	"An exact step definition has priority over the ones with a pattern, like when running a step."

	exactStepDefinitions at: (HeraExactStepDefinition for: aString) ifPresent: [ :executableStep |
		^ executableStep isDefinedBy: aStepMethod ].
	patternStepDefinitions keysAndValuesDo: [ :stepDefinition :executableStep |
		((executableStep isDefinedBy: aStepMethod) and: [ stepDefinition matches: aString ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'accessing' }
HeraAcceptanceTest >> methodFor: aStepAstNode in: aScenarioOutlineAstNode [

	| dataTable dataTableAstNode resolvedStepDescription |
	aScenarioOutlineAstNode ifNil: [ ^ self methodForStepDescription: aStepAstNode description ].
	dataTableAstNode := aScenarioOutlineAstNode examples ifNil: [ ^ nil ] ifNotNil: [ :examples| examples examplesDataTable].
	dataTable := dataTableAstNode dataTable ifNil: [ ^ nil ].
	dataTable isEmpty ifTrue: [ ^ nil ].
	dataTable asDictionaries do: [ :parametersAndValues |
		resolvedStepDescription := aStepAstNode description heraParameterFormat: parametersAndValues.
		(self methodForStepDescription: resolvedStepDescription) ifNotNil: [ :stepMethod | ^ stepMethod ] ].
	^ nil
]

{ #category : 'accessing' }
HeraAcceptanceTest >> methodForStepDescription: aString [

	exactStepDefinitions at: (HeraExactStepDefinition for: aString) ifPresent: [ :executableStep | ^ executableStep stepMethod ].
	patternStepDefinitions keysAndValuesDo: [ :stepDefinition :executableStep |
		(stepDefinition matches: aString) ifTrue: [ ^ executableStep stepMethod ] ].
	^ nil
]

{ #category : 'preferences' }
HeraAcceptanceTest >> prefersDoubleQuotedStringArgumentsInStepDefinitions [
	"Answer true when double quotes are preferred.
	 Answer false when single quotes are preferred."

	^ true
]

{ #category : 'printing' }
HeraAcceptanceTest >> printOn: aStream [

	super printOn: aStream.
	aStream space; print: featureSelector 
]

{ #category : 'private' }
HeraAcceptanceTest >> regexStringForMatchStepDefinition: stepDefinition [

	^ stepDefinition copyReplaceAll: '{string}' with: '"([^"]+)"'
]

{ #category : 'private' }
HeraAcceptanceTest >> registerExecutableStep: anExecutableStep forPatternStepDefinition: aStepDefinition [
	"A step definition overrides the ones with the same pattern in superclasses. The superclasses are registered first.
	Step definitions with the same pattern in one class are all kept, because they are ambiguous."

	| stepClass overriddenStepDefinitions |
	stepClass := anExecutableStep stepMethod methodClass.
	overriddenStepDefinitions := patternStepDefinitions keys select: [ :each |
		each class = aStepDefinition class and: [
			each pattern = aStepDefinition pattern and: [
				stepClass inheritsFrom: (patternStepDefinitions at: each) stepMethod methodClass ] ] ].
	overriddenStepDefinitions do: [ :each | patternStepDefinitions removeKey: each ].
	patternStepDefinitions at: aStepDefinition put: anExecutableStep
]

{ #category : 'private' }
HeraAcceptanceTest >> registerExecutableStep: anExecutableStep forStepMethod: aCompiledMethod [

	| arguments stepDescription stepDefinition |
	arguments := (aCompiledMethod pragmaAt: #heraStepDefinition:) argumentAt: 1.
	stepDescription := arguments last.
	arguments size = 2 ifTrue: [
		exactStepDefinitions at: (HeraExactStepDefinition for: stepDescription) put: anExecutableStep.
		^ self ].
	arguments size = 3 ifFalse: [ Error signal: 'Unexpected step definition' ].
	arguments second = #match ifTrue: [
		stepDefinition := HeraMatchStepDefinition for: stepDescription.
		self prefersDoubleQuotedStringArgumentsInStepDefinitions
			ifFalse: [ stepDefinition preferSingleQuotedStringArguments].
		self registerExecutableStep: anExecutableStep forPatternStepDefinition: stepDefinition.
		^ self ].
	arguments second = #regex ifTrue: [
		self registerExecutableStep: anExecutableStep forPatternStepDefinition: (HeraRegexStepDefinition for: stepDescription).
		^ self ].
	Error signal: 'Unexpected step definition'
]

{ #category : 'private' }
HeraAcceptanceTest >> registerHelper: aHelper [

	aHelper acceptanceTest: self.
	helpers add: aHelper
]

{ #category : 'initialization' }
HeraAcceptanceTest >> registerHelpers [
	"By default, there are no helpers.
	 Override and send #registerHelper:."
]

{ #category : 'private' }
HeraAcceptanceTest >> resolvedDescriptionsOf: aStepAstNode in: aScenarioOutlineAstNode [
	"The scenario outline is nil when the step is not part of one."

	| description examples |
	description := aStepAstNode description.
	examples := aScenarioOutlineAstNode ifNotNil: [ aScenarioOutlineAstNode examples ].
	(examples isNil or: [ examples examplesDataTable dataTable isEmpty ]) ifTrue: [ ^ { description } ].
	^ examples examplesDataTable dataTable asDictionaries collect: [ :parametersAndValues |
		description heraParameterFormat: parametersAndValues ]
]

{ #category : 'dsl' }
HeraAcceptanceTest >> rule: aTitleString [

	^ HeraRule new title: aTitleString
]

{ #category : 'running' }
HeraAcceptanceTest >> runStep: aStep [

	| executableStep |
	executableStep := self executableStepForStepDescription: aStep description argument: aStep argumentValue.
	executableStep ifNil: [ HeraStepDefinitionNotFoundError signal ].
	executableStep run
]

{ #category : 'dsl' }
HeraAcceptanceTest >> scenario: aTitleString [

	^ HeraScenario new title: aTitleString
]

{ #category : 'dsl' }
HeraAcceptanceTest >> scenarioOutline: aTitleString [

	^ HeraScenarioOutline new title: aTitleString
]

{ #category : 'failures' }
HeraAcceptanceTest >> signalFailure: aString [

	<debuggerCompleteToSender>

	HeraFailure signal: aString
]

{ #category : 'accessing state' }
HeraAcceptanceTest >> stateAt: aKeyObject [

	^ state at: aKeyObject
]

{ #category : 'accessing state' }
HeraAcceptanceTest >> stateAt: aKeyObject ifAbsent: aBlock [

	^ state at: aKeyObject ifAbsent: aBlock
]

{ #category : 'accessing state' }
HeraAcceptanceTest >> stateAt: keyObject put: valueObject [

	^ state at: keyObject put: valueObject
]

{ #category : 'steps' }
HeraAcceptanceTest >> stepDebug [
	
	<heraStepDefinition: #(When 'I debug')>

	self halt: 'Debug step'
]

{ #category : 'steps' }
HeraAcceptanceTest >> stepIStartTheStopwatch [

	<heraStepDefinition: #(When 'I start the stopwatch')>

	self stateAt: #stopwatchStart put: DateAndTime now
]

{ #category : 'steps' }
HeraAcceptanceTest >> stepIStopTheStopwatch [

	<heraStepDefinition: #(When 'I stop the stopwatch')>

	self stateAt: #stopwatchEnd put: DateAndTime now
]

{ #category : 'accessing' }
HeraAcceptanceTest >> stepMethodsForStepDescription: aString [
	"Answer all step methods that can run for the step. An exact step definition has priority over the ones with a pattern.
	There is no priority between step definitions with a pattern, so the step is ambiguous when there is more than one step method."

	| stepMethods |
	exactStepDefinitions at: (HeraExactStepDefinition for: aString) ifPresent: [ :executableStep |
		^ { executableStep stepMethod } ].
	stepMethods := OrderedCollection new.
	patternStepDefinitions keysAndValuesDo: [ :stepDefinition :executableStep |
		(stepDefinition matches: aString) ifTrue: [ stepMethods add: executableStep stepMethod ] ].
	^ (stepMethods sorted: [ :some :other | some printString <= other printString ]) asArray
]

{ #category : 'steps' }
HeraAcceptanceTest >> stepNotImplemented [

	<debuggerCompleteToSender>

	HeraStepNotImplemented signal: 'Step not implemented.'
	
]

{ #category : 'steps' }
HeraAcceptanceTest >> stepTheStopwatchShowsLessThan: duration [

	<heraStepDefinition: #(Then match 'the stopwatch shows less than {duration}')>

	| elapsed |
	elapsed := (self stateAt: #stopwatchEnd) - (self stateAt: #stopwatchStart).
	self
		assert: elapsed < duration
		description: [ 'The stopwatch shows {1}, which is more than {2}.' format: {
			self humanReadableElapsed: elapsed .
			duration humanReadablePrintString } ]
]
