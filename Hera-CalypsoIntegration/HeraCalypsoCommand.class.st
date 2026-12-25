"
I am the abstract superclass of the commands that Hera adds to the Calypso system browser.

I hide the differences between the Pharo versions. In Pharo 13 and 14, Calypso commands are Commander 1 commands. As of Pharo 15, they are Commander 2 commands, and Calypso has its own activation classes.
"
Class {
	#name : 'HeraCalypsoCommand',
	#superclass : 'ClyBrowserCommand',
	#instVars : [
		'selectedClass'
	],
	#category : 'Hera-CalypsoIntegration',
	#package : 'Hera-CalypsoIntegration'
}

{ #category : 'activation' }
HeraCalypsoCommand class >> activationClassNamed: calypsoClassName orElse: commanderClassName [
	"Pharo 15 does not support the Commander 1 activations for Calypso commands. They even break the world menu, because its context does not understand #isAboutBrowserItemType:."

	^ self environment
		at: calypsoClassName
		ifAbsent: [ self environment at: commanderClassName ]
]

{ #category : 'activation' }
HeraCalypsoCommand class >> contextMenuActivationClass [

	^ self activationClassNamed: #ClyContextMenuActivation orElse: #CmdContextMenuActivation
]

{ #category : 'testing' }
HeraCalypsoCommand class >> isAbstract [

	^ self == HeraCalypsoCommand
]

{ #category : 'activation' }
HeraCalypsoCommand class >> shortcutActivationClass [

	^ self activationClassNamed: #ClyShortcutActivation orElse: #CmdShortcutActivation
]

{ #category : 'accessing' }
HeraCalypsoCommand >> defaultMenuItemName [

	^ 'Open in Hera Feature Browser'
]

{ #category : 'execution' }
HeraCalypsoCommand >> execute [
	"Pharo 13 and 14 send #prepareFullExecutionInContext: before executing the command. Pharo 15 only sets the context."

	selectedClass ifNil: [ self readSelectionFrom: self context ].
	self openFeatureBrowser
]

{ #category : 'accessing' }
HeraCalypsoCommand >> name [
	"Pharo 15 uses the name as the label of the menu item."

	^ self defaultMenuItemName
]

{ #category : 'execution' }
HeraCalypsoCommand >> openFeatureBrowser [

	self subclassResponsibility
]

{ #category : 'execution' }
HeraCalypsoCommand >> prepareFullExecutionInContext: aBrowserContext [
	"Only sent by Pharo 13 and 14. There is no super send because Pharo 15 does not define this method."

	self readSelectionFrom: aBrowserContext
]

{ #category : 'execution' }
HeraCalypsoCommand >> readSelectionFrom: aBrowserContext [

	self subclassResponsibility
]
