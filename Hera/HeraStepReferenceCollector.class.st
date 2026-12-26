"
I collect the step nodes in a feature that are defined by a given step method. I find a step in the same way as Hera does when it runs the step, so I support step definitions with Cucumber expressions and regular expressions, and steps with parameters in a scenario outline.
"
Class {
	#name : 'HeraStepReferenceCollector',
	#superclass : 'HeraAstVisitor',
	#instVars : [
		'acceptanceTest',
		'stepMethod',
		'stepNodes',
		'currentScenarioOutlineAstNode'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
HeraStepReferenceCollector >> acceptanceTest: anAcceptanceTest [

	acceptanceTest := anAcceptanceTest
]

{ #category : 'accessing' }
HeraStepReferenceCollector >> stepMethod: aStepMethod [

	stepMethod := aStepMethod
]

{ #category : 'accessing' }
HeraStepReferenceCollector >> stepNodesIn: aFeatureAstNode [
	"Answer the step nodes that are defined by the step method, in the order of the script."

	stepNodes := OrderedCollection new.
	self visit: aFeatureAstNode.
	^ stepNodes
]

{ #category : 'private - visiting' }
HeraStepReferenceCollector >> visitBackgroundAndScenariosOf: aFeatureOrRuleAstNode [

	aFeatureOrRuleAstNode background ifNotNil: [ :background | self visit: background ].
	aFeatureOrRuleAstNode scenarios do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitBackgroundAstNode: aBackgroundAstNode [

	aBackgroundAstNode steps do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitCommentAstNode: aCommentAstNode [
	"A comment is not defined by a step method."
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitFeatureAstNode: aFeatureAstNode [

	self visitBackgroundAndScenariosOf: aFeatureAstNode.
	aFeatureAstNode rules do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitRuleAstNode: aRuleAstNode [

	self visitBackgroundAndScenariosOf: aRuleAstNode
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitScenarioAstNode: aScenarioAstNode [

	aScenarioAstNode steps do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitScenarioOutlineAstNode: aScenarioOutlineAstNode [

	currentScenarioOutlineAstNode := aScenarioOutlineAstNode.
	aScenarioOutlineAstNode steps do: [ :each | self visit: each ].
	currentScenarioOutlineAstNode := nil
]

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitStepAstNode: aStepAstNode [

	(acceptanceTest isStep: aStepAstNode in: currentScenarioOutlineAstNode definedBy: stepMethod)
		ifTrue: [ stepNodes add: aStepAstNode ]
]
