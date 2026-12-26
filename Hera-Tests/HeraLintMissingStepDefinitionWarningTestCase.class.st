Class {
	#name : 'HeraLintMissingStepDefinitionWarningTestCase',
	#superclass : 'HeraUnitTestCase',
	#category : 'Hera-Tests-Linter',
	#package : 'Hera-Tests',
	#tag : 'Linter'
}

{ #category : 'running' }
HeraLintMissingStepDefinitionWarningTestCase >> describedClass [

	^ HeraLintMissingStepDefinitionWarning
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testHighlightColorColor [

	self assert: subject highlightColor equals: Hera settings syntaxTheme undefinedStepBackgroundColor
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testHighlightColorInLightTheme [

	Hera settings syntaxLightThemeDuring: [
		self assert: subject highlightColor equals: HeraSyntaxLightTheme new undefinedStepBackgroundColor ]
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testIconColor [

	self assert: subject iconColor equals: Hera settings syntaxTheme undefinedStepIconColor
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testIconColorInLightTheme [

	Hera settings syntaxLightThemeDuring: [ self assert: subject iconColor isNil ]
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testIconName [

	self assert: subject iconName equals: #uncommentedClass
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testPrintString [

	subject message: 'some message'.
	self assert: subject printString equals: 'a HeraLintMissingStepDefinitionWarning : some message'
]

{ #category : 'tests' }
HeraLintMissingStepDefinitionWarningTestCase >> testUnderlineColor [

	self assert: subject underlineColor isNil
]
