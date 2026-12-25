Class {
	#name : 'HeraAcceptanceTestWithCommentsForTesting',
	#superclass : 'HeraAcceptanceTestForTesting',
	#category : 'Hera-AcceptanceTestsForTesting',
	#package : 'Hera-AcceptanceTestsForTesting'
}

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithComments [

	<heraFeature: 'With comments'>

	^ (self feature: 'With comments')
		scenarios: {
			(self scenario: 'Commented scenario')
				comment: 'First comment';
				given: 'I am ready';
				comment: 'I pause';
				then: 'I am done';
				comment: 'Last comment' }
]

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithCommentsInBackground [

	<heraFeature: 'With comments in background'>

	^ (self feature: 'With comments in background')
		background: (self background
			comment: 'First comment';
			given: 'I am ready';
			comment: 'I pause');
		scenarios: {
			(self scenario: 'Scenario after background')
				then: 'I am done' }
]

{ #category : 'features' }
HeraAcceptanceTestWithCommentsForTesting >> featureWithOnlyComments [

	<heraFeature: 'With only comments'>

	^ (self feature: 'With only comments')
		scenarios: {
			(self scenario: 'Scenario without steps')
				comment: 'Given I am ready' }
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepIAmDone [

	<heraStepDefinition: #(Then 'I am done')>
]

{ #category : 'steps' }
HeraAcceptanceTestWithCommentsForTesting >> stepIAmReady [

	<heraStepDefinition: #(Given 'I am ready')>
]
