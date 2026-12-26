Class {
	#name : 'HeraRunnableScript',
	#superclass : 'Object',
	#instVars : [
		'instructions',
		'instructionPointer',
		'filter',
		'acceptanceTests',
		'totalScenarioCount'
	],
	#category : 'Hera-Instructions',
	#package : 'Hera',
	#tag : 'Instructions'
}

{ #category : 'instance creation' }
HeraRunnableScript class >> forAll: acceptanceTests [

	^ self new acceptanceTests: acceptanceTests
]

{ #category : 'initialization' }
HeraRunnableScript >> acceptanceTests: acceptanceTestsCollection [

	acceptanceTests := acceptanceTestsCollection.
	instructionPointer := 0
]

{ #category : 'building' }
HeraRunnableScript >> addInstructionsForScenarios: scenarios backgrounds: backgrounds to: instructionCollection [
	"The steps of the backgrounds run before the steps of each scenario, in the given order. A background can be nil."

	scenarios do: [ :eachScenario |
		totalScenarioCount := totalScenarioCount + 1.
		instructionCollection add: (HeraStartScenarioInstruction for: eachScenario).
		instructionCollection add: HeraBeforeScenarioHookInstruction new.
		backgrounds do: [ :eachBackground |
			eachBackground ifNotNil: [
				eachBackground steps do: [ :eachStep |
					instructionCollection add: (self backgroundInstructionForStep: eachStep) ] ] ].
		eachScenario steps do: [ :eachStep |
			instructionCollection add: (self instructionForStep: eachStep) ].
		instructionCollection add: HeraAfterScenarioHookInstruction new.
		instructionCollection add: HeraEndScenarioInstruction new ]
]

{ #category : 'testing' }
HeraRunnableScript >> atEndOfScenario [

	^ self peekNextInstruction isScenarioEnd
]

{ #category : 'private' }
HeraRunnableScript >> backgroundInstructionForStep: aStep [

	aStep isComment ifTrue: [ ^ HeraBackgroundCommentInstruction for: aStep ].
	^ HeraBackgroundStepInstruction new stepInstruction: (self instructionForStep: aStep)
]

{ #category : 'building' }
HeraRunnableScript >> featureInstructionsFor: feature [

	| featureInstructions |
	featureInstructions := OrderedCollection new.
	self
		addInstructionsForScenarios: (self filteredScenariosOf: feature)
		backgrounds: { feature background }
		to: featureInstructions.
	feature rules do: [ :eachRule |
		(self filteredScenariosOf: eachRule) ifNotEmpty: [ :filteredScenarios |
			featureInstructions add: (HeraStartRuleInstruction for: eachRule).
			eachRule background ifNotNil: [ :background |
				featureInstructions add: (HeraBackgroundInstruction new background: background) ].
			self
				addInstructionsForScenarios: filteredScenarios
				backgrounds: { feature background . eachRule background }
				to: featureInstructions.
			featureInstructions add: HeraEndRuleInstruction new ] ].
	featureInstructions ifNotEmpty: [
		feature background ifNotNil: [ :background |
			featureInstructions addFirst: (HeraBackgroundInstruction new background: background) ] ].
	^ featureInstructions
]

{ #category : 'accessing' }
HeraRunnableScript >> filter [

	^ filter
]

{ #category : 'initialization' }
HeraRunnableScript >> filter: aFilter [

	filter := aFilter
]

{ #category : 'private' }
HeraRunnableScript >> filteredScenariosOf: aRuleOrFeature [

	^ aRuleOrFeature scenariosWithResolvedParameters select: [ :each | filter selects: each ]
]

{ #category : 'testing' }
HeraRunnableScript >> hasMoreInstructions [

	^ instructionPointer < self instructions size
]

{ #category : 'initialization' }
HeraRunnableScript >> initialize [

	super initialize.
	filter := HeraNoFilter new.
	totalScenarioCount := 0
]

{ #category : 'building' }
HeraRunnableScript >> initializeInstructions [

	| featureCount  |
	instructions := OrderedCollection new.
	instructions add: (HeraStartFeaturesInstruction for: acceptanceTests size).
	featureCount := 0.
	acceptanceTests do: [ :acceptanceTest |
		(self featureInstructionsFor: acceptanceTest feature) ifNotEmpty: [ :featureInstructions |
			featureCount := featureCount + 1.
			instructions
				add: (HeraStartFeatureInstruction for: acceptanceTest);
				addAll: featureInstructions;
				add: HeraEndFeatureInstruction new ] ] .
	instructions add: HeraEndFeaturesInstruction new.
	instructions add: HeraResultSummaryInstruction new.
	instructions first featureCount: featureCount.
	^ instructions
]

{ #category : 'private' }
HeraRunnableScript >> instructionForStep: aStep [

	aStep isComment ifTrue: [ ^ HeraCommentInstruction for: aStep ].
	aStep description = 'I pause' ifTrue: [ ^ HeraPauseInstruction for: aStep ].
	^ HeraRunStepInstruction for: aStep
]

{ #category : 'accessing' }
HeraRunnableScript >> instructions [

	^ instructions ifNil: [ self initializeInstructions ]
]

{ #category : 'performing' }
HeraRunnableScript >> nextInstruction [

	instructionPointer := instructionPointer + 1.
	^ self instructions at: instructionPointer
]

{ #category : 'testing' }
HeraRunnableScript >> nextInstructionCannotBeStepped [

	^ self peekNextInstruction canBeStepped not
]

{ #category : 'performing' }
HeraRunnableScript >> peekNextInstruction [

	^ self instructions at: instructionPointer + 1 ifAbsent: [ ^ nil ]
]

{ #category : 'performing' }
HeraRunnableScript >> performNextFor: aRunner [

	self nextInstruction performFor: aRunner
]

{ #category : 'accessing' }
HeraRunnableScript >> totalScenarioCount [

	^ totalScenarioCount
]
