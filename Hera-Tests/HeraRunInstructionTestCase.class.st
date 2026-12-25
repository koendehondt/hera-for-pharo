Class {
	#name : 'HeraRunInstructionTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Instructions',
	#package : 'Hera-Tests',
	#tag : 'Instructions'
}

{ #category : 'running' }
HeraRunInstructionTestCase >> describedClass [

	^ HeraRunInstruction
]

{ #category : 'tests' }
HeraRunInstructionTestCase >> testCanBeStepped [

	| stepableInstructionClasses unsteppableInstructionClasses |
	unsteppableInstructionClasses := {
		HeraStartFeaturesInstruction .
		HeraEndFeaturesInstruction .
		HeraEndFeatureInstruction .
		HeraEndRuleInstruction .
		HeraEndScenarioInstruction .
		HeraBeforeScenarioHookInstruction .
		HeraAfterScenarioHookInstruction .
		HeraCommentInstruction .
		HeraBackgroundCommentInstruction .
		HeraResultSummaryInstruction }.
	unsteppableInstructionClasses do: [ :each | self deny: each new canBeStepped ].
	stepableInstructionClasses := self describedClass allSubclasses
		removeAll: unsteppableInstructionClasses;
		remove: HeraHookInstruction;
		yourself.
	stepableInstructionClasses do: [ :each | self assert: each new canBeStepped ]
]
