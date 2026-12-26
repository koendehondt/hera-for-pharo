"
I collect the step nodes in a feature that are defined by a given step method. I find a step in the same way as Hera does when it runs the step, so I support step definitions with Cucumber expressions and regular expressions, and steps with parameters in a scenario outline.
"
Class {
	#name : 'HeraStepReferenceCollector',
	#superclass : 'HeraFeatureStepVisitor',
	#instVars : [
		'stepMethod',
		'stepNodes'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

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

{ #category : 'visiting' }
HeraStepReferenceCollector >> visitStepAstNode: aStepAstNode [

	(acceptanceTest isStep: aStepAstNode in: currentScenarioOutlineAstNode definedBy: stepMethod)
		ifTrue: [ stepNodes add: aStepAstNode ]
]
