-- liquibase formatted sql
--
-- Brings a database of the released 3.1.0 to 3.1.1. These changes were first written in
-- update_db_workflow_forms_automatic_assignment-3.0.1-3.1.0.sql, after 3.1.0 was built: a database already at 3.1.0 never runs a script
-- whose target is 3.1.0 or below. The guards mark a change that is already there as ran. The decoding changesets rewrite the data once:
-- they are guarded on the former changesets, whatever their result.
--

-- changeset workflow-formsautomaticassignment:update_db_workflow_forms_automatic_assignment-3.1.0-3.1.1-remove-hand-escaping.sql
-- preconditions onFail:MARK_RAN onError:WARN
-- comment formerly update_db_workflow_forms_automatic_assignment-3.0.1-3.1.0-remove-hand-escaping.sql
-- LUT-36210: catch-up of workflow-formsautomaticassignment:update_db_workflow_forms_automatic_assignment-3.0.0-3.0.1.sql (LUT-33153). That block was added to the develop
-- branch after the 3.0.1 release was cut: the 3.0.1 war does not ship update_db_workflow_forms_automatic_assignment-3.0.0-3.0.1.sql and, its target version
-- not being above 3.0.1, a database installed or upgraded at 3.0.1 never runs it. Its body is copied as is below.
-- It is idempotent (a value without these built-ins is not updated): it runs again harmlessly on the databases that
-- already ran the original block, and the original block stays in place for the databases older than 3.0.1.
-- LUT-33153 (FreeMarker HTML auto-escaping): the mail message, the mail subject and the label of the link to the form
-- response of workflow_forms_auto_assignment_cf are FreeMarker templates (with the question_<id> markers of the user's
-- responses) rendered with HTML auto-escaping. Hand escaping (?html, ?xhtml, ?xml, ?rtf, ?web_safe) no longer parses: the
-- notification would fail at run time. It is removed; auto-escaping escapes the marker values of the message, and the
-- subject is written unescaped.
-- This script rewrites site data (table workflow_forms_auto_assignment_cf, the 3 columns below). Idempotent: a value
-- without these built-ins is not updated.
-- Not handled, to review by hand: <#escape>/<#noescape> directives, and a built-in inside a <script> of a message (it
-- needs ?js_string there). To list them before the upgrade:
--   SELECT id_task FROM workflow_forms_auto_assignment_cf WHERE message LIKE '%<#escape%' OR message LIKE '%<script%';

UPDATE workflow_forms_auto_assignment_cf SET message = REPLACE( REPLACE( REPLACE( REPLACE( REPLACE( message, '?html', '' ), '?xhtml', '' ), '?xml', '' ), '?rtf', '' ), '?web_safe', '' )
  WHERE message LIKE '%?html%' OR message LIKE '%?xhtml%' OR message LIKE '%?xml%' OR message LIKE '%?rtf%' OR message LIKE '%?web_safe%';
UPDATE workflow_forms_auto_assignment_cf SET subject = REPLACE( REPLACE( REPLACE( REPLACE( REPLACE( subject, '?html', '' ), '?xhtml', '' ), '?xml', '' ), '?rtf', '' ), '?web_safe', '' )
  WHERE subject LIKE '%?html%' OR subject LIKE '%?xhtml%' OR subject LIKE '%?xml%' OR subject LIKE '%?rtf%' OR subject LIKE '%?web_safe%';
UPDATE workflow_forms_auto_assignment_cf SET label_link_view_form_response = REPLACE( REPLACE( REPLACE( REPLACE( REPLACE( label_link_view_form_response, '?html', '' ), '?xhtml', '' ), '?xml', '' ), '?rtf', '' ), '?web_safe', '' )
  WHERE label_link_view_form_response LIKE '%?html%' OR label_link_view_form_response LIKE '%?xhtml%' OR label_link_view_form_response LIKE '%?xml%' OR label_link_view_form_response LIKE '%?rtf%' OR label_link_view_form_response LIKE '%?web_safe%';

-- changeset workflow-formsautomaticassignment:update_db_workflow_forms_automatic_assignment-3.1.0-3.1.1-decode-entities.sql
-- preconditions onFail:MARK_RAN onError:MARK_RAN
-- precondition-sql-check expectedResult:0 SELECT COUNT(1) FROM DATABASECHANGELOG WHERE ID='update_db_workflow_forms_automatic_assignment-3.0.0-3.0.1.sql-decode-entities' AND AUTHOR='workflow-formsautomaticassignment'
-- precondition-sql-check expectedResult:0 SELECT COUNT(*) FROM DATABASECHANGELOG WHERE ID = 'update_db_workflow_forms_automatic_assignment-3.0.1-3.1.0-decode-entities.sql' AND AUTHOR = 'workflow-formsautomaticassignment'
-- comment formerly update_db_workflow_forms_automatic_assignment-3.0.1-3.1.0-decode-entities.sql
-- LUT-36210: catch-up of workflow-formsautomaticassignment:update_db_workflow_forms_automatic_assignment-3.0.0-3.0.1.sql-decode-entities (LUT-34109), added to the develop
-- branch after the 3.0.1 release was cut: a database installed or upgraded at 3.0.1 never runs it. Its body is
-- copied as is below. Guarded by the original id: a database that already ran it (installed before 3.0.1 and upgraded
-- with a later snapshot or beta), or that recorded it at install (fresh install of a later version, data never filtered),
-- marks this block as ran without decoding a second time. The decoding assumes that the data was typed under the
-- input filter of lutece-core 8.0.x; back up the database before the upgrade.
-- comment decodes, once, the HTML entities the removed input filter of lutece-core 8 (sanitizeFilterMode, LUT-34109) wrote into the plain text values: the title, the sender, the subject, the recipients and the label of the link to the form response of the task configuration. The mail message, typed with the rich text editor, is left as it is.
-- This block rewrites the data of the site. Back up the database before the upgrade. It must run ONCE only: run
-- again, it would decode a second time a text that really holds an entity (a typed &lt; stored as &amp;lt; becomes &lt;
-- once, then < the second time). Only the values matching LIKE '%&%;%' are concerned; to list them before the upgrade,
-- run the WHERE clauses below in a SELECT.
UPDATE workflow_forms_auto_assignment_cf SET title = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(title, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE title LIKE '%&%;%';
UPDATE workflow_forms_auto_assignment_cf SET sender_name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(sender_name, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE sender_name LIKE '%&%;%';
UPDATE workflow_forms_auto_assignment_cf SET subject = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(subject, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE subject LIKE '%&%;%';
UPDATE workflow_forms_auto_assignment_cf SET label_link_view_form_response = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(label_link_view_form_response, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE label_link_view_form_response LIKE '%&%;%';
UPDATE workflow_forms_auto_assignment_cf SET recipients_cc = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(recipients_cc, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE recipients_cc LIKE '%&%;%';
UPDATE workflow_forms_auto_assignment_cf SET recipients_bcc = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(recipients_bcc, '&#39;', ''''), '&#x27;', ''''), '&#34;', '"'), '&quot;', '"'), '&#96;', '`'), '&#61;', '='), '&#64;', '@'), '&#43;', '+'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&') WHERE recipients_bcc LIKE '%&%;%';
