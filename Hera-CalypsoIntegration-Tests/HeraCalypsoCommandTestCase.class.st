Class {
	#name : 'HeraCalypsoCommandTestCase',
	#superclass : 'HeraUnitTestCase',
	#instVars : [
		'initialOpenFeatureBrowsers'
	],
	#category : 'Hera-CalypsoIntegration-Tests',
	#package : 'Hera-CalypsoIntegration-Tests'
}

{ #category : 'testing' }
HeraCalypsoCommandTestCase class >> isAbstract [

	^ self == HeraCalypsoCommandTestCase
]

{ #category : 'helpers' }
HeraCalypsoCommandTestCase >> activationOf: anActivationClass in: aContext [

	^ (anActivationClass visibleInstancesInContext: aContext) detect: [ :each | each annotatedClass = self describedClass ]
]

{ #category : 'helpers' }
HeraCalypsoCommandTestCase >> contextOf: aContextClass on: anObject [

	| item |
	item := ClyDataSourceItem of: nil value: (ClyBrowserItem named: anObject name with: anObject).
	^ aContextClass new
		selectedItems: { item };
		yourself
]

{ #category : 'helpers' }
HeraCalypsoCommandTestCase >> openFeatureBrowsers [

	^ (self currentWorld windowsSatisfying: [ :window | window model presenter isKindOf: HeraFeatureBrowser ])
		collect: [ :each | each model presenter ]
		as: Set
]

{ #category : 'helpers' }
HeraCalypsoCommandTestCase >> openedFeatureBrowsers [

	^ self openFeatureBrowsers difference: initialOpenFeatureBrowsers
]

{ #category : 'helpers' }
HeraCalypsoCommandTestCase >> selectedContext [
	"Answer a context in which the command can be executed."

	^ self subclassResponsibility
]

{ #category : 'running' }
HeraCalypsoCommandTestCase >> setUp [

	super setUp.
	initialOpenFeatureBrowsers := self openFeatureBrowsers
]

{ #category : 'running' }
HeraCalypsoCommandTestCase >> tearDown [

	self openedFeatureBrowsers do: [ :each | each window close ].
	super tearDown
]

{ #category : 'tests' }
HeraCalypsoCommandTestCase >> testContextMenuItem [

	| context activator |
	context := self selectedContext.
	activator := (self activationOf: self describedClass contextMenuActivationClass in: context) newActivatorFor: context.
	self assert: activator menuItemName equals: 'Open in Hera Feature Browser'
]

{ #category : 'tests' }
HeraCalypsoCommandTestCase >> testExecuteOpensFeatureBrowserOnSelection [

	| context |
	context := self selectedContext.
	((self activationOf: self describedClass contextMenuActivationClass in: context) newActivatorFor: context) executeCommand.
	self assert: self openedFeatureBrowsers size equals: 1.
	self assert: self openedFeatureBrowsers anyOne selectedMethodItem isNotNil
]

{ #category : 'tests' }
HeraCalypsoCommandTestCase >> testShortcut [

	| activation |
	activation := self activationOf: self describedClass shortcutActivationClass in: self selectedContext.
	self assert: activation keyCombination equals: (KMKeyCombinationSequence first: $o meta next: $h meta)
]

{ #category : 'tests' }
HeraCalypsoCommandTestCase >> testWorldMenuIsNotBroken [
	"When an activation does not support the context of the world menu, an image with Hera cannot be restarted."

	self assert: ((CmdContextMenuActivation visibleInstancesInContext: CmdWorldMenuContext new) noneSatisfy: [ :each |
			 each annotatedClass = self describedClass ])
]
