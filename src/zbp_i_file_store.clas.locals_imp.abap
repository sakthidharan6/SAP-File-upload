CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.

    CLASS-DATA:
      mt_file_create TYPE TABLE OF zfile_store,
      mt_file_update TYPE TABLE OF zfile_store,
      mt_file_delete TYPE TABLE OF zfile_store.

ENDCLASS.
" --- 2. Handler Class (Interaction Phase) ---
CLASS lhc_filestore DEFINITION
  INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations
      FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations
      FOR filestore RESULT result.

    METHODS create
      FOR MODIFY
      IMPORTING entities FOR CREATE filestore.

    METHODS update
      FOR MODIFY
      IMPORTING entities FOR UPDATE filestore.

    METHODS delete
      FOR MODIFY
      IMPORTING keys FOR DELETE filestore.

    METHODS read
      FOR READ
      IMPORTING keys FOR READ filestore RESULT result.

    METHODS lock
      FOR LOCK
      IMPORTING keys FOR LOCK filestore.

ENDCLASS.
CLASS lhc_filestore IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD create.

    DATA: ls_db TYPE zfile_store.

    SELECT SINGLE FROM zfile_store
      FIELDS MAX( file_id )
      INTO @DATA(lv_max_id).

    LOOP AT entities INTO DATA(ls_entity).

      lv_max_id += 1.

      ls_db-client      = sy-mandt.
      ls_db-file_id     = lv_max_id.
      ls_db-file_name   = ls_entity-FileName.
      ls_db-mime_type   = ls_entity-MimeType.
      ls_db-file_data   = ls_entity-FileData.
      ls_db-file_size   = xstrlen( ls_entity-FileData ).
      ls_db-created_by  = sy-uname.

      GET TIME STAMP FIELD ls_db-created_at.

      APPEND ls_db TO lcl_buffer=>mt_file_create.

      INSERT VALUE #(
        %cid = ls_entity-%cid
        FileID = lv_max_id
      ) INTO TABLE mapped-filestore.

    ENDLOOP.

  ENDMETHOD.



  METHOD update.

    DATA: ls_db TYPE zfile_store.

    LOOP AT entities INTO DATA(ls_entity).

      SELECT SINGLE *
        FROM zfile_store
        WHERE file_id = @ls_entity-FileID
        INTO @ls_db.

      IF sy-subrc = 0.

        IF ls_entity-%control-FileName = if_abap_behv=>mk-on.
          ls_db-file_name = ls_entity-FileName.
        ENDIF.

        IF ls_entity-%control-FileData = if_abap_behv=>mk-on.
          ls_db-file_data = ls_entity-FileData.
          ls_db-mime_type = ls_entity-MimeType.
          ls_db-file_size = xstrlen( ls_entity-FileData ).
        ENDIF.

        APPEND ls_db TO lcl_buffer=>mt_file_update.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.



  METHOD delete.

    DATA: ls_db TYPE zfile_store.

    LOOP AT keys INTO DATA(ls_key).

      ls_db-file_id = ls_key-FileID.

      APPEND ls_db TO lcl_buffer=>mt_file_delete.

    ENDLOOP.

  ENDMETHOD.



  METHOD read.

    DATA: ls_db TYPE zfile_store.

    LOOP AT keys INTO DATA(ls_key).

      SELECT SINGLE *
        FROM zfile_store
        WHERE file_id = @ls_key-FileID
        INTO @ls_db.

      IF sy-subrc = 0.

        INSERT VALUE #(
          FileID     = ls_db-file_id
          FileName   = ls_db-file_name
          MimeType   = ls_db-mime_type
          FileSize   = ls_db-file_size
          FileData   = ls_db-file_data
          CreatedBy  = ls_db-created_by
          CreatedAt  = ls_db-created_at
        ) INTO TABLE result.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.



  METHOD lock.
  ENDMETHOD.

ENDCLASS.
" --- 3. Saver Class (Save Sequence Phase) ---
CLASS lsc_zi_file_store DEFINITION
  INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.
CLASS lsc_zi_file_store IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.


  METHOD check_before_save.
  ENDMETHOD.


  METHOD save.

    IF lcl_buffer=>mt_file_create IS NOT INITIAL.

      INSERT zfile_store
        FROM TABLE @lcl_buffer=>mt_file_create.

    ENDIF.


    IF lcl_buffer=>mt_file_update IS NOT INITIAL.

      UPDATE zfile_store
        FROM TABLE @lcl_buffer=>mt_file_update.

    ENDIF.


    IF lcl_buffer=>mt_file_delete IS NOT INITIAL.

      LOOP AT lcl_buffer=>mt_file_delete INTO DATA(ls_del).

        DELETE FROM zfile_store
          WHERE file_id = @ls_del-file_id.

      ENDLOOP.

    ENDIF.

  ENDMETHOD.


  METHOD cleanup.

    CLEAR:
      lcl_buffer=>mt_file_create,
      lcl_buffer=>mt_file_update,
      lcl_buffer=>mt_file_delete.

  ENDMETHOD.


  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
