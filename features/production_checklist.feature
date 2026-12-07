Feature: Production crew and checklist
  A production manager can add crew and assign a task.
  The assigned crew member can complete the task.

  Scenario: A manager assigns an audio task and sees it completed
    Given a production with a manager and an available crew account
    When the manager adds the crew member to the show
    And the manager assigns the crew member an audio task
    And the crew member signs in and completes the task
    Then the manager sees the task marked completed
