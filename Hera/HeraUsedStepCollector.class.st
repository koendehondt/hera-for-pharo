"
I collect the step methods that can run for the steps in a feature.
"
Class {
	#name : 'HeraUsedStepCollector',
	#superclass : 'HeraFeatureStepVisitor',
	#instVars : [
		'usedStepMethods'
	],
	#category : 'Hera-Analysis',
	#package : 'Hera',
	#tag : 'Analysis'
}

{ #category : 'accessing' }
HeraUsedStepCollector >> usedStepMethodsIn: aFeatureAstNode [
	"Answer the step methods that can run for the steps in the feature."

	usedStepMethods := OrderedCollection new.
	self visit: aFeatureAstNode.
	^ usedStepMethods
]

{ #category : 'visiting' }
HeraUsedStepCollector >> visitStepAstNode: aStepAstNode [

	(acceptanceTest resolvedDescriptionsOf: aStepAstNode in: currentScenarioOutlineAstNode) do: [ :each |
		usedStepMethods addAll: (acceptanceTest stepMethodsForStepDescription: each) ]
]
