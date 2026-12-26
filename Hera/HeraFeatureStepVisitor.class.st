"
I am an abstract visitor of the steps in a feature: the steps in backgrounds, scenarios and scenario outlines, also when they are in a rule. My subclasses implement #visitStepAstNode:.
"
Class {
	#name : 'HeraFeatureStepVisitor',
	#superclass : 'HeraAstVisitor',
	#instVars : [
		'acceptanceTest',
		'currentScenarioOutlineAstNode'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
HeraFeatureStepVisitor >> acceptanceTest: anAcceptanceTest [

	acceptanceTest := anAcceptanceTest
]

{ #category : 'private - visiting' }
HeraFeatureStepVisitor >> visitBackgroundAndScenariosOf: aFeatureOrRuleAstNode [

	aFeatureOrRuleAstNode background ifNotNil: [ :background | self visit: background ].
	aFeatureOrRuleAstNode scenarios do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitBackgroundAstNode: aBackgroundAstNode [

	aBackgroundAstNode steps do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitCommentAstNode: aCommentAstNode [
	"A comment is not defined by a step method."
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitFeatureAstNode: aFeatureAstNode [

	self visitBackgroundAndScenariosOf: aFeatureAstNode.
	aFeatureAstNode rules do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitRuleAstNode: aRuleAstNode [

	self visitBackgroundAndScenariosOf: aRuleAstNode
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitScenarioAstNode: aScenarioAstNode [

	aScenarioAstNode steps do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitScenarioOutlineAstNode: aScenarioOutlineAstNode [

	currentScenarioOutlineAstNode := aScenarioOutlineAstNode.
	aScenarioOutlineAstNode steps do: [ :each | self visit: each ].
	currentScenarioOutlineAstNode := nil
]

{ #category : 'visiting' }
HeraFeatureStepVisitor >> visitStepAstNode: aStepAstNode [

	self subclassResponsibility
]
