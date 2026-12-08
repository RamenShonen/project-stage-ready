Feature: Production readiness
  A critical issue blocks approval until a production manager resolves it.

  Scenario: A manager resolves a reported issue before approving the show
    Given a production with an assigned crew member and a production manager
    When the crew member reports a critical audio issue
    Then the manager cannot mark the production Ready
    When the manager resolves the issue with a note
    And the manager marks the production Ready
    Then the production shows a Ready approval with its approver
