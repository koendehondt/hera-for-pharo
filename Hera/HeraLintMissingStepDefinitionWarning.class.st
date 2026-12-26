"
My instances describe a missing step.

A missing step definition has to be fixed to run a feature.
"
Class {
	#name : 'HeraLintMissingStepDefinitionWarning',
	#superclass : 'HeraLintIssue',
	#category : 'Hera-Linter',
	#package : 'Hera',
	#tag : 'Linter'
}

{ #category : 'accessing' }
HeraLintMissingStepDefinitionWarning >> highlightColor [

	^ Hera settings syntaxTheme undefinedStepBackgroundColor
]

{ #category : 'accessing' }
HeraLintMissingStepDefinitionWarning >> iconColor [

	^ Hera settings syntaxTheme undefinedStepIconColor
]

{ #category : 'accessing' }
HeraLintMissingStepDefinitionWarning >> iconName [

	^ #uncommentedClass
]

{ #category : 'accessing' }
HeraLintMissingStepDefinitionWarning >> underlineColor [

	^ nil
]
