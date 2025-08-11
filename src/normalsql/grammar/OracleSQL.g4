/**

  Copyright 2025 Jason Osgood

  Grammar for Oracle SQL 23.

  Will use either GPL, Apache License (, or both?) once I figure out
  what's best, normal, expected.

*/

grammar OracleSQL;

options {
    caseInsensitive = true;
}

 
administer_key_management
  : 'ADMINISTER' 'KEY' 'MANAGEMENT'
    ( keystore_management_clauses
    | key_management_clauses
    | secret_management_clauses
    | zero_downtime_software_patching_clauses
    )
  ;

alter_analytic_view
   : 'ALTER'  'ANALYTIC'  'VIEW'  ( 'IF'  'EXISTS'  )? ( schema '.' )? analytic_view_name
   (  'RENAME'  'TO'  new_av_name | 'COMPILE'  | alter_add_cache_clause | alter_drop_cache_clause  )
  ;

alter_attribute_dimension
   : 'ALTER'  'ATTRIBUTE'  'DIMENSION'  ( 'IF'  'EXISTS'  )? ( schema '.' )?
  attr_dim_name  (  'RENAME'  'TO'  new_attr_dim_name | 'COMPILE'   )
  ;

alter_audit_policy
  : 'ALTER'  'AUDIT'  'POLICY'  policy
  ( 'ADD'   privilege_audit_clause?   action_audit_clause?   role_audit_clause?  )?
  ( 'DROP'   privilege_audit_clause?   action_audit_clause?   role_audit_clause?  )?
  ( 'CONDITION'   (  'DROP'  | 'audit_condition'
    'EVALUATE'  'PER'   (  'STATEMENT'  | 'SESSION'  | 'INSTANCE'   )  ) )?
  ( 'ONLY'  'TOPLEVEL'  )?
  ;

alter_cluster
  : 'ALTER'  'CLUSTER'  ( 'IF'  'EXISTS'  )? ( schema '.' )? cluster
   (  physical_attributes_clause
  | 'SIZE'  size_clause
  | ( 'MODIFY'  'PARTITION'  partition )? allocate_extent_clause
  | deallocate_unused_clause
  | 'CACHE'  | 'NOCACHE'
    )+
   parallel_clause?
  ;

alter_database
  : 'ALTER'  'DATABASE'   database?
   (  startup_clauses
  | recovery_clauses
  | database_file_clauses
  | logfile_clauses
  | controlfile_clauses
  | standby_database_clauses
  | default_settings_clauses
  | instance_clauses
  | security_clause
  | prepare_clause
  | drop_mirror_copy
  | lost_write_protection
  | cdb_fleet_clauses
  | property_clause
  | replay_upgrade_clause
   )
  ;

alter_database_dictionary
  : 'ALTER'  'DATABASE'  'DICTIONARY'
    (  'ENCRYPT'  'CREDENTIALS'
   | 'REKEY'  'CREDENTIALS'
   | 'DELETE'  'CREDENTIALS'  'KEY'
    )
  ;

alter_database_link
  : 'ALTER'   'SHARED'?    'PUBLIC'?   'DATABASE'  'LINK'  ( 'IF'  'EXISTS'  )? dblink
   (  'CONNECT'   (   '('  'TO'  user 'IDENTIFIED'  'BY'  password  dblink_authentication?   ')'
            | 'WITH'  credential  )
  | dblink_authentication
   )
  ;

alter_dimension
  : 'ALTER'  'DIMENSION'  ( schema '.' )? dimension
   (  'ADD'  ( level_clause
        | hierarchy_clause
        | attribute_clause
        | extended_attribute_clause
        )
   )+
  |
   (  'DROP'  ( 'LEVEL'  level ( 'RESTRICT'  | 'CASCADE'  )?
         | 'HIERARCHY'  hierarchy
         | 'ATTRIBUTE'  attribute ( 'LEVEL'  level ( 'COLUMN'  column )? )*
         )
   )+
  |
  'COMPILE'
   ;

alter_diskgroup
  : 'ALTER'  'DISKGROUP'
    (  diskgroup_name
     (   (   (  add_disk_clause | drop_disk_clause  )
        ( ','  (  add_disk_clause | drop_disk_clause  ) )*
      | resize_disk_clause
       )  rebalance_diskgroup_clause?
    | replace_disk_clause
    | rename_disk_clause
    | disk_online_clause
    | disk_offline_clause
    | rebalance_diskgroup_clause
    | check_diskgroup_clause
    | diskgroup_template_clauses
    | diskgroup_directory_clauses
    | diskgroup_alias_clauses
    | diskgroup_volume_clauses
    | diskgroup_attributes
    | drop_diskgroup_file_clause
    | convert_redundancy_clause
    | usergroup_clauses
    | user_clauses
    | file_permissions_clause
    | file_owner_clause
    | scrub_clause
    | quotagroup_clauses
    | filegroup_clauses
     )
  |  (  diskgroup_name ( ',' diskgroup_name )*
    | 'ALL'
      )  (  undrop_disk_clause
      | diskgroup_availability
      | enable_disable_volume
       )
   )
  ;

alter_domain
  : 'ALTER'   'USECASE'?   'DOMAIN'  ( 'IF'  'EXISTS'  )? ( schema '.' )? domain_name
   '('   '('  'ADD'  | 'MODIFY'  ')'  'DISPLAY'  display_expression"
  | 'DROP'  'DISPLAY'
   |  '('  'ADD'  | 'MODIFY'   ')'  'ORDER'  order_expression
  | 'DROP'  'ORDER'   ')'
  | annotations_clause
  ;

alter_flashback_archive
  : 'ALTER'  'FLASHBACK'  'ARCHIVE'  flashback_archive
   (  'SET'  'DEFAULT'
   |  (  'ADD'  | 'MODIFY'   ) 'TABLESPACE'  tablespace flashback_archive_quota?
  | 'REMOVE'  'TABLESPACE'  tablespace_name
  | 'MODIFY'  'RETENTION'  flashback_archive_retention
  | 'PURGE'   (  'ALL'  | 'BEFORE'   (  'SCN'  expr | 'TIMESTAMP'  expr  )  )
  | ( 'NO') ? 'OPTIMIZE'  'DATA'
    )
  ;

alter_function
  : 'ALTER'  'FUNCTION'  ( 'IF'  'EXISTS'  )? ( schema '.' )? function_name
   (  function_compile_clause |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )  )
  ;

alter_hierarchy
  : 'ALTER'  'HIERARCHY'  ( 'IF'  'EXISTS'  )? ( schema '.' )? hierarchy_name
   (  'RENAME'  'TO'  new_hier_name | 'COMPILE'   )
  ;

alter_index
  : 'ALTER'  'INDEX'  ( schema '.' )? index_name  index_ilm_clause?
   (   (  deallocate_unused_clause
    | allocate_extent_clause
    | shrink_clause
    | parallel_clause
    | physical_attributes_clause
    | logging_clause
    | partial_index_clause
     )+
  | rebuild_clause (  (  'DEFERRED'  | 'IMMEDIATE'   ) 'INVALIDATION'  )?
  | 'PARAMETERS'   '('  'ODCI_parameters'  ')'
  | 'COMPILE'
   |  (  'ENABLE'  | 'DISABLE'   )
  | 'UNUSABLE'   'ONLINE'?   (  (  'DEFERRED'  | 'IMMEDIATE'   ) 'INVALIDATION'  )?
  | 'VISIBLE'  | 'INVISIBLE'
   | 'RENAME'  'TO'  new_name
  | 'COALESCE'   'CLEANUP'?    'ONLY'?    parallel_clause?
  |  (  'MONITORING'  | 'NOMONITORING'   ) 'USAGE'
   | 'UPDATE'  'BLOCK'  'REFERENCES'
   | alter_index_partitioning
  | annotations_clause
   )
  ;

alter_indextype
  : 'ALTER'  'INDEXTYPE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? indextype
   (   (  'ADD'  | 'DROP'   ) ( schema '.' )? operator  '('  parameter_types  ')'
    ( ','  (  'ADD'  | 'DROP'   ) ( schema '.' )? operator  '('  parameter_types  ')'  )*  using_type_clause?
  | 'COMPILE'
    )
  ( 'WITH'  'LOCAL'   'RANGE'?   'PARTITION'  )?  storage_table_clause?
  ;

alter_inmemory_join_group
  : 'ALTER'  'INMEMORY'  'JOIN'  'GROUP'  ( 'IF'  'EXISTS'  )? ( schema '.' )? join_group
   (  'ADD'  | 'REMOVE'   )  '('  ( schema '.' )? table  '('  column  ')'   ')'
  ;

alter_java
  : 'ALTER'  'JAVA'  ( 'IF'  'EXISTS'  )?
   (  'SOURCE'  | 'CLASS'   ) ( schema '.' )? object_name
  ( 'RESOLVER'
      '('   (  match_string ( ',' )?  (  schema_name | '-'  )  )+  ')'
  )?
   (   (  'COMPILE'  | 'RESOLVE'   )
  | invoker_rights_clause
   )
  ;

alter_json_relational_duality_view
  : 'ALTER'  'JSON'   'RELATIONAL'?   'DUALITY'  'VIEW'  ( 'IF'  'EXISTS'  )?
  view_name duality_view_replication_clause
  ;

alter_library
  : 'ALTER'  'LIBRARY'  ( 'IF'  'EXISTS'  )? ( schema '.' )? library_name
   (  library_compile_clause |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )  )
  ;

alter_lockdown_profile
  : 'ALTER'  'LOCKDOWN'  'PROFILE'
    (  lockdown_features
  | lockdown_options
  | lockdown_statements
    ( 'USERS'  '='  (  'ALL'  | 'COMMON'  | 'LOCAL'   ) )?
   )
  ;

alter_materialized_view
  : 'ALTER'  'MATERIALIZED'  'VIEW'  ( 'IF'  'EXISTS'  )?
  ( schema '.' )? materialized_view
  ( physical_attributes_clause
  | modify_mv_column_clause
  | table_compression
  | inmemory_table_clause
  | LOB_storage_clause ( ',' LOB_storage_clause )*
  | modify_LOB_storage_clause ( ',' modify_LOB_storage_clause )*
  | alter_table_partitioning
  | parallel_clause
  | logging_clause
  | allocate_extent_clause
  | deallocate_unused_clause
  | shrink_clause
  |  (  'CACHE'  | 'NOCACHE'   )
  )?
   alter_iot_clauses?
  ( 'USING'  'INDEX'  physical_attributes_clause )?
  ( 'MODIFY'  scoped_table_ref_constraint
  | alter_mv_refresh
  )?
   evaluation_edition_clause?
  (  (  'ENABLE'  | 'DISABLE'   ) 'ON'  'QUERY'  'COMPUTATION'  )?
  ( alter_query_rewrite_clause
  |  '('  'ENABLE'  | 'DISABLE'   ')'  'CONCURRENT'  'REFRESH'
   | 'COMPILE'
   | 'CONSIDER'  'FRESH'
   )?
   annotations_clause?
  ;

alter_materialized_view_log
  : 'ALTER'  'MATERIALIZED'  'VIEW'  'LOG'  ( 'IF'  'EXISTS'  )?  'FORCE'? 
  'ON'  ( schema '.' )? table
  ( physical_attributes_clause
  | add_mv_log_column_clause
  | alter_table_partitioning
  | parallel_clause
  | logging_clause
  | allocate_extent_clause
  | shrink_clause
  | move_mv_log_clause
  |  (  'CACHE'  | 'NOCACHE'   )
  )?  mv_log_augmentation?   mv_log_purge_clause?   for_refresh_clause?
  ;

alter_materialized_zonemap
  : 'ALTER'  'MATERIALIZED'  'ZONEMAP'  ( 'IF'  'EXISTS'  )? ( schema '.' )? zonemap_name
   (  alter_zonemap_attributes
  | zonemap_refresh_clause
  |  (  'ENABLE'  | 'DISABLE'   ) 'PRUNING'
   | 'COMPILE'
   | 'REBUILD'
   | 'UNUSABLE'
    )
  ;

alter_mle_env
  : 'ALTER'  'MLE'  'ENV'  ( 'IF'  'EXISTS'  )? ( schema '.')? name
   '('  'ADD'  'IMPORTS'   '('   '(' import_name 'MODULE'  ( schema '.')? mle_module_name ')' ( ',' '(' import_name 'MODULE'  ( schema '.')? mle_module_name ')' )*  ')'
  | 'DROP'  'IMPORTS'   '('   '(' import_name ')' ( ',' '(' import_name ')' )*  ')'
  | 'ALTER'  'IMPORTS'   '('   '(' import_name 'MODULE'  ( schema '.')? mle_module_name ')'  ( ',' '(' import_name 'MODULE'  ( schema '.')? mle_module_name ')' )*  ')'
  | 'SET'  'LANGUAGE'  'OPTIONS'  option_string
  | 'COMPILE'
    ')'
  ;

alter_mle_module
  : 'ALTER'  'MLE'  'MODULE'  ( 'IF'  'EXISTS'  )? ( schema '.')? module_name
  'SET'  'METADATA'  'USING'  'CLOB'  ( '(' )? 'CLOB'  ( ')' )?
  ;

alter_operator
  : 'ALTER'  'OPERATOR'  ( 'IF'  'EXISTS'  )? ( schema '.' )? operator
   (  add_binding_clause
  | drop_binding_clause
  | 'COMPILE'
    )
  ;

alter_outline
  : 'ALTER'  'OUTLINE'  ( 'PUBLIC'  | 'PRIVATE'  )? outline
   (  'REBUILD'
   | 'RENAME'  'TO'  new_outline_name
  | 'CHANGE'  'CATEGORY'  'TO'  new_category_name
  |  'ENABLE'  | 'DISABLE'
    )+
  ;

alter_package
  : 'ALTER'  'PACKAGE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? package_name
   (  package_compile_clause |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )  )
  ;

alter_pluggable_database
  : 'ALTER'  'PLUGGABLE'  'DATABASE'
    (  pdb_unplug_clause
  | pdb_settings_clauses
  | pdb_datafile_clause
  | pdb_recovery_clauses
  | pdb_change_state
  | pdb_change_state_from_root
  | application_clauses
  | snapshot_clauses
  | prepare_clause
  | drop_mirror_copy
  | lost_write_protection
  | pdb_managed_recovery
  | ( 'ENABLE'  | 'DISABLE'  )? 'BACKUP'
    )
  ;

alter_pmem_filestore
  : 'ALTER'  'PMEM'  'FILESTORE'  filestore_name
   '('
   '('  ( 'RESIZE'  size_clause )? | autoextend_clause  ')'
  |  '('  'MOUNT'  (  '(' 'MOUNTPOINT'  file_path | 'BACKINGFILE'  file_name ')'  )?  'FORCE'?    ')'
  | 'DISMOUNT'
    ')'
  ;

alter_procedure
  : 'ALTER'  'PROCEDURE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? procedure_name
   (  procedure_compile_clause |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )  )
  ;

alter_profile
  : 'ALTER'  'PROFILE'  profile 'LIMIT'
   ( resource_parameters | password_parameters )+
  ( 'CONTAINER'  '='  (  'CURRENT'  | 'ALL'   ) )?
  ;

alter_property_graph
  : 'ALTER'  'PROPERTY'  'GRAPH'  ( 'IF'  'EXISTS'  )? ( schema '.' )? graph_name 'COMPILE'
   ;

alter_resource_cost
  : 'ALTER'  'RESOURCE'  'COST'
    (  ( 'CPU_PER_SESSION'
     | 'CONNECT_TIME'
     | 'LOGICAL_READS_PER_SESSION'
     | 'PRIVATE_SGA'
     ) integer
   )+
  ;

alter_role
  : 'ALTER'  'ROLE'  role
   (  'NOT'  'IDENTIFIED'
   | 'IDENTIFIED'
      (  'BY'  password
    | 'USING'  ( schema '.' )? package
    | 'EXTERNALLY'
     | 'GLOBALLY'  'AS'  ' ( domain_name_of_directory_group |  '('  'AZURE_ROLE'  '=' value  ')'
                    | 'IAM_GROUP_NAME'  '=' value )? '
     )
   )
  ( 'CONTAINER'  '='  (  'CURRENT'  | 'ALL'   ) )?
  ;

alter_rollback_segment
  : 'ALTER'  'ROLLBACK'  'SEGMENT'  rollback_segment
   (  'ONLINE'
   | 'OFFLINE'
   | storage_clause
  | 'SHRINK'  ( 'TO'  size_clause )?
   )
  ;

alter_sequence
  : 'ALTER'  'SEQUENCE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? sequence
  (
   (  'INCREMENT'  'BY'  | 'START'  'WITH'   ) integer
  |  (  'MAXVALUE'  integer | 'NOMAXVALUE'   )
  |  (  'MINVALUE'  integer | 'NOMINVALUE'   )
  | 'RESTART'
   |  (  'CYCLE'  | 'NOCYCLE'   )
  |  (  'CACHE'  integer | 'NOCACHE'   )
  |  (  'ORDER'  | 'NOORDER'   )
  |  (  'KEEP'  | 'NOKEEP'   )
  |  (  'SCALE'   ( 'EXTEND'  | 'NOEXTEND'  ) | 'NOSCALE'   )
  |  (  'SHARD'   ( 'EXTEND'  | 'NOEXTEND'  ) | 'NOSHARD'   )
  |  'SESSION'  | 'GLOBAL'
   )+
  ;

alter_session
  : 'ALTER'  'SESSION'
    (  'ADVISE'   (  'COMMIT'  | 'ROLLBACK'  | 'NOTHING'   )
  | 'CLOSE'  'DATABASE'  'LINK'  dblink
  |  (  'ENABLE'  | 'DISABLE'   ) 'COMMIT'  'IN'  'PROCEDURE'
   |  (  'ENABLE'  | 'DISABLE'   ) 'GUARD'
   |  (  'ENABLE'  | 'DISABLE'  | 'FORCE'   ) 'PARALLEL'
      (  'DML'  | 'DDL'  | 'QUERY'   ) ( 'PARALLEL'  integer )?
  |  (  'ENABLE'  'RESUMABLE'  ( 'TIMEOUT'  integer )? ( 'NAME'  string )?
    | 'DISABLE'  'RESUMABLE'
      )
  |  (  'ENABLE'  | 'DISABLE'   ) 'SHARD'  'DDL'
   | 'SYNC'  'WITH'  'PRIMARY'
   | alter_session_set_clause
   )
  ;

alter_synonym
  : 'ALTER'  ( 'IF'  'EXISTS'  )? 'PUBLIC'?   'SYNONYM'  ( schema '.' )? synonym
   (  'EDITIONABLE'  | 'NONEDITIONABLE'  | 'COMPILE'   )
  ;

alter_system
  : 'ALTER'  'SYSTEM'
    (  archive_log_clause
  | checkpoint_clause
  | check_datafiles_clause
  | distributed_recov_clauses
  | flush_clause
  | end_session_clauses
  | 'SWITCH'  'LOGFILE'
   |  (  'SUSPEND'  | 'RESUME'   )
  | quiesce_clauses
  | rolling_migration_clauses
  | rolling_patch_clauses
  | security_clauses
  | affinity_clauses
  | shutdown_dispatcher_clause
  | 'REGISTER'
   | 'SET'  alter_system_set_clause
    alter_system_set_clause*
  | 'RESET'  alter_system_reset_clause
    alter_system_reset_clause*
  | 'RELOCATE'  'CLIENT'  client_id
  | cancel_sql_clause
   )
  ;

alter_table
  : 'ALTER'  'TABLE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? table
   memoptimize_read_clause?   memoptimize_write_clause?
  ( alter_table_properties
  | column_clauses
  | constraint_clauses
  | alter_table_partitioning (  (  'DEFERRED'  | 'IMMEDIATE'   ) 'INVALIDATION'  )?
  | alter_external_table
  | move_table_clause
  | modify_to_partitioned
  | modify_opaque_type
  | immutable_table_clauses
  | blockchain_table_clauses
  )?
  ( enable_disable_clause
  |  (  'ENABLE'  | 'DISABLE'   )
     (  'TABLE'  'LOCK'  | 'ALL'  'TRIGGERS'  | 'CONTAINER_MAP'  | 'CONTAINERS_DEFAULT'   )
  )*
  ;

alter_tablespace
  : 'ALTER'  'TABLESPACE'  ( 'IF'  'EXISTS'  )? tablespace alter_tablespace_attrs
  ;

alter_tablespace_set
  : 'ALTER'  'TABLESPACE'  'SET'  tablespace_set alter_tablespace_attrs
  ;

alter_trigger
  : 'ALTER'  'TRIGGER'  ( 'IF'  'EXISTS'  )? ( schema '.' )? trigger_name
   (  trigger_compile_clause
  |  (  ENABLE| 'DISABLE'   )
  | 'RENAME'  'TO'  new_name
  |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )
   )
  ;

alter_type
  : 'ALTER'  'TYPE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? type_name
   (  alter_type_clause |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )  )
  ;

alter_user
  : 'ALTER'  'USER'  ( 'IF'  'EXISTS'  )?
   (  user
     (  'IDENTIFIED'
       (  '(' 'BY'  password ( 'REPLACE'  old_password )? ')'
      |  '('  'EXTERNALLY'  ( 'AS'  ' certificate_'DN'  ' | 'AS'  ' kerberos_principal_name ' )? ')'
      |  '('  'GLOBALLY'  ( 'AS'  '  directory_'DN'?   | ( ( 'AZURE_USER'  | 'AZURE_ROLE'  ) '=' value )?
                        | ( ( 'IAM_GROUP_NAME'  | 'IAM_PRINCIPAL_NAME'
                             | 'IAM_PRINCIPAL_OCID'  ) '=' value )? ')'  ')?  ')'
      )
    |    'NO'  'AUTHENTICATION'
     | ( 'ADD'  | 'UPDATE'  )   'FACTOR'  'auth_method' 'AS'  'external_name'
    |  '('  'DEFAULT'  'COLLATION'  collation_name  ')'
    |  '('  'DEFAULT'  'TABLESPACE'  tablespace  ')'
    |  'LOCAL'?   'TEMPORARY'  'TABLESPACE'  ( tablespace | tablespace_group_name )
    |  (  'QUOTA'  ( size_clause
              | 'UNLIMITED'
               ) 'ON'  tablespace
       )+
    | 'PROFILE'  profile
    | 'DEFAULT'  'ROLE'  ( role ( ',' role )*
                   | 'ALL'  ( 'EXCEPT'  role ( ',' role )* )?
                   | 'NONE'
                     )
    | 'PASSWORD'  'EXPIRE'
     | 'ACCOUNT'  ( 'LOCK'  | 'UNLOCK'  )
    | 'ENABLE'  'EDITIONS'  ( 'FOR'  object_type ( ',' object_type )* )?  'FORCE'? 
    | ( 'HTTP') ? 'DIGEST'  ( 'ENABLE'  | 'DISABLE'  )
    | 'CONTAINER'  '=' ( 'CURRENT'  | 'ALL'  )
    | ( 'ENABLE'  | 'DISABLE'  ) 'DICTIONARY'  'PROTECTION'
     |   'READ'  'ONLY'    |   'READ'  'WRITE'
     | container_data_clause
     )+
  | user ( ',' user )* proxy_clause
  }
  ;

alter_view
  : 'ALTER'  'VIEW'  ( 'IF'  'EXISTS'  )? ( schema '.' )? view
   (  'ADD'  out_of_line_constraint
  | 'MODIFY'  'CONSTRAINT'  constraint
     (  'RELY'  | 'NORELY'   )
  | 'DROP'   (  'CONSTRAINT'  constraint
         | 'PRIMARY'  'KEY'
          | 'UNIQUE'   '(' column ( ',' column )* ')'
          )
  |  (  'COMPILE'  | 'RECOMPILE'   )
  |  (  'READ'  'ONLY'  | 'READ'  'WRITE'   )
  |  (  'EDITIONABLE'  | 'NONEDITIONABLE'   )
  | annotations_clause
   )
  ;

analyze
  : 'ANALYZE'
    (   (  'TABLE'  ( schema '.' )? table
    | 'INDEX'  ( schema '.' )? index
     )  partition_extension_clause?
  | 'CLUSTER'  ( schema '.' )? cluster
   )
   (  validation_clauses
  | 'LIST'  'CHAINED'  'ROWS'   into_clause?
  | 'DELETE'   'SYSTEM'?   'STATISTICS'
    )
  ;

associate_statistics
  : 'ASSOCIATE'  'STATISTICS'  'WITH'
    (  column_association | function_association  )
   storage_table_clause?
  ;

audit
  : 'AUDIT'
    (  'POLICY'  policy
    (  (  'BY'  user ( ',' user)*  )
    |  (  'EXCEPT'  user ( ',' user)*  )
    | by_users_with_roles )?
    ( 'WHENEVER'   'NOT'?   'SUCCESSFUL'  )?
   )
  |
   (  'CONTEXT'  'NAMESPACE'  namespace 'ATTRIBUTES'  attribute ( ',' attribute )*
    ( ',' 'CONTEXT'  'NAMESPACE'  namespace 'ATTRIBUTES'  attribute ( ',' attribute )* )*
    ( 'BY'  user ( ',' user)* )?
   )
  ;

call
  : 'CALL'
    (  routine_clause
  | object_access_expression
   )
  ( 'INTO'  ':' host_variable
    (  'INDICATOR'?   ':' indicator_variable )? )?
  ;

comment
  : 'COMMENT'  'ON'
    (  'AUDIT'  'POLICY'  policy
  | 'COLUMN'  ( schema '.' )?
     (  table '.' | view '.' | materialized_view '.'  ) column
  | 'EDITION'  edition_name
  | 'INDEXTYPE'  ( schema '.' )? indextype
  | 'MATERIALIZED'  'VIEW'  materialized_view
  | 'MINING'  'MODEL'  ( schema '.' )? model
  | 'OPERATOR'  ( schema '.' )? operator
  | 'TABLE'  ( schema '.' )?  (  table | view  )
   )
  'IS'  string
  ;

commit
  : 'COMMIT'   'WORK'? 
  ( 'COMMENT'  string
  | 'WRITE'  ( 'WAIT'  | 'NOWAIT'  )? ( 'IMMEDIATE'  | 'BATCH'  )?
  ;

  | 'FORCE'  string ( ',' integer )?
  )?
  ;

create_analytic_view
  : 'CREATE'  ( 'OR'  'REPLACE'  )? (  'FORCE'  | 'NOFORCE'   )?
  'ANALYTIC'  'VIEW'  ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.' )? analytic_view
  ( 'SHARING'  '='  '('  'METADATA'  | 'NONE'   ')'  )?
  classification_clause*
  using_clause
  dim_by_clause
  measures_clause
   default_measure_clause?
   default_aggregate_clause?
   cache_clause?
   fact_columns_clause?
   qry_transform_clause?
  ;

create_attribute_dimension
  : 'CREATE'  ( 'OR'  'REPLACE'  )? ( 'FORCE'  | 'NOFORCE'  )? 'ATTRIBUTE'  'DIMENSION'
   ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.' )? attr_dimension
  ( 'SHARING'  '='  '('  'METADATA'  | 'NONE'   ')'  )?
  classification_clause* )?
  ( 'DIMENSION'  'TYPE'   (  'STANDARD'  | 'TIME'   ) )?
  attr_dim_using_clause
  attributes_clause
  attr_dim_level_clause*
   all_clause?
  ;

create_audit_policy
  : 'CREATE'  'AUDIT'  'POLICY'  policy
   privilege_audit_clause?   action_audit_clause?   role_audit_clause?
  ( 'WHEN'  'audit_condition' 'EVALUATE'  'PER'   (  'STATEMENT'  | 'SESSION'  | 'INSTANCE'   ) )?
  ( 'ONLY'  'TOPLEVEL'  )?
  ( 'CONTAINER'  '='  (  'ALL'  | 'CURRENT'   ) )?
  ;

create_cluster
  : 'CREATE'  'CLUSTER'  ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.' )? cluster ( 'SHARING'  '='  '('  'METADATA'  | 'NONE'   ')'  )?
   '(' column datatype ( 'COLLATE'  column_collation_name )?  'SORT'? 
   ( ',' column datatype ( 'COLLATE'  column_collation_name )?  'SORT'?   )*
   ')'
  (  (  physical_attributes_clause
    | 'SIZE'  size_clause
    | 'TABLESPACE'  tablespace
    | ( 'INDEX'
       | ( 'SINGLE'  'TABLE'  )?
        'HASHKEYS'  integer ( 'HASH'  'IS'  expr )?
      )
     )+
  )?
   parallel_clause?
  ( 'NOROWDEPENDENCIES'  | 'ROWDEPENDENCIES'  )?
  ( 'CACHE'  | 'NOCACHE'  )?  cluster_range_partitions?
  ;

create_context
  : 'CREATE'  ( 'OR'  'REPLACE'  )? 'CONTEXT'  namespace
  'USING'  ( schema '.' )? package
  ( 'SHARING'  '='  '('  'METADATA'  | 'NONE'   ')'  )?
  ( 'INITIALIZED'   (  'EXTERNALLY'  | 'GLOBALLY'   )
  | 'ACCESSED'  'GLOBALLY'
   )?
  ;

create_controlfile
  : 'CREATE'  'CONTROLFILE'
    'REUSE'?    'SET'?   'DATABASE'  database
   logfile_clause?
   (  'RESETLOGS'  | 'NORESETLOGS'   )
  ( 'DATAFILE'  file_specification
    ( ',' file_specification )* )?
  ( 'MAXLOGFILES'  integer
  | 'MAXLOGMEMBERS'  integer
  | 'MAXLOGHISTORY'  integer
  | 'MAXDATAFILES'  integer
  | 'MAXINSTANCES'  integer
  |  (  'ARCHIVELOG'  | 'NOARCHIVELOG'   )
  | 'FORCE'  'LOGGING'
   | 'SET'  'STANDBY'  'LOGGING'  'FOR'   ( 'DATA'  'AVAILABILITY'  | 'LOAD'  'PERFORMANCE'  )
  )*
   character_set_clause?
  ;

create_database
  : 'CREATE'  'DATABASE'   database?
   (  'USER'  'SYS'  'IDENTIFIED'  'BY'  password
  | 'USER'  'SYSTEM'  'IDENTIFIED'  'BY'  password
  | 'CONTROLFILE'  'REUSE'
   | 'MAXDATAFILES'  integer
  | 'MAXINSTANCES'  integer
  | 'CHARACTER'  'SET'  charset
  | 'NATIONAL'  'CHARACTER'  'SET'  charset
  | 'SET'  'DEFAULT'
     ( 'BIGFILE'  | 'SMALLFILE'  ) 'TABLESPACE'
   | database_logging_clauses
  | tablespace_clauses
  | set_time_zone_clause
  | ( 'BIGFILE'  | 'SMALLFILE'  )? 'USER_DATA'  'TABLESPACE'  tablespace_name
    'DATAFILE'  datafile_tempfile_spec ( ',' datafile_tempfile_spec )*
  | enable_pluggable_database
   )+
  ;

create_database_link
  : 'CREATE'   'SHARED'?    'PUBLIC'?   'DATABASE'  'LINK'  ( 'IF'  'NOT'  'EXISTS'  )? dblink
  ( 'CONNECT'
      (  'TO'   (  'CURRENT_USER'  | user 'IDENTIFIED'  'BY'  password  dblink_authentication?   )
    | 'WITH'  credential  )
    }
  | dblink_authentication
  )*
  ( 'USING'  connect_string )?
  ;

create_dimension
  : 'CREATE'  'DIMENSION'  ( schema '.' )? dimension
  level_clause...
   (  hierarchy_clause
  | attribute_clause
  | extended_attribute_clause
   )+
  ;

create_directory
  : 'CREATE'  ( 'OR'  'REPLACE'  )? 'DIRECTORY'  ( 'IF'  'NOT'  'EXISTS'  )? directory
  ( 'SHARING'  '='  (  'METADATA'  | 'NONE'   ) )?
  'AS'  'path_name'
  ;

drop_analytic_view
  : 'DROP'  'ANALYTIC'  'VIEW'  ( 'IF'  'EXISTS'  )? ( schema '.' )? analytic_view_name
  ;

drop_attribute_dimension
  : 'DROP'  'ATTRIBUTE'  'DIMENSION'  ( 'IF'  'EXISTS'  )? ( schema '.' )? attr_dimension_name
  ;

drop_audit_policy
  : 'DROP'  'AUDIT'  'POLICY'  policy
  ;

drop_cluster
  : 'DROP'  'CLUSTER'  ( 'IF'  'EXISTS'  )? ( schema '.' )? cluster
  ( 'INCLUDING'  'TABLES'  ( 'CASCADE'  'CONSTRAINTS'  )? )?
  ;

drop_context
  : 'DROP'  'CONTEXT'  namespace
  ;

drop_database
  : 'DROP'  'DATABASE'
   ;

drop_database_link
  : 'DROP'   'PUBLIC'?   'DATABASE'  'LINK'  ( 'IF'  'EXISTS'  )? dblink
  ;

drop_dimension
  : 'DROP'  'DIMENSION'  ( schema '.' )? dimension
  ;

drop_directory
  : 'DROP'  'DIRECTORY'  ( 'IF'  'EXISTS'  )? directory_name
  ;

drop_diskgroup
  : 'DROP'  'DISKGROUP'  diskgroup_name
  ( 'FORCE'  'INCLUDING'  'CONTENTS'
   |  (  'INCLUDING'  | 'EXCLUDING'   ) 'CONTENTS'
   )?
  ;

drop_domain
  : 'DROP'   'USECASE'?   'DOMAIN'  ( 'IF'  'EXISTS'  )? ( schema '.')? domain_name ( 'FORCE'   'PRESERVE'?   )?
  ;

drop_edition
  : 'DROP'  'EDITION'  ( 'IF'  'EXISTS'  )? edition ( 'CASCADE') ?
  ;

drop_flashback_archive
  : 'DROP'  'FLASHBACK'  'ARCHIVE'  flashback_archive
  ;

drop_function
  : 'DROP'  'FUNCTION'  ( 'IF'  'EXISTS'  )? ( schema '.' )? function_name
  ;

drop_hierarchy
  : 'DROP'  'HIERARCHY'  ( 'IF'  'EXISTS'  )? ( schema '.' )? hierarchy_name
  ;

drop_index
  : 'DROP'  'INDEX'  ( 'IF'  'EXISTS'  )? ( schema '.' )? index  'ONLINE'?    'FORCE'?   (  (  'DEFERRED'  | 'IMMEDIATE'   ) 'INVALIDATION'  )?
  ;

drop_indextype
  : 'DROP'  'INDEXTYPE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? indextype  'FORCE'? 
  ;

drop_inmemory_join_group
  : 'DROP'  'INMEMORY'  'JOIN'  'GROUP'  ( 'IF'  'EXISTS'  )? ( schema '.' )? join_group
  ;

drop_java
  : 'DROP'  'JAVA'  ( 'IF'  'EXISTS'  )? (  'SOURCE'  | 'CLASS'  | 'RESOURCE'   )
  ( schema '.' )? object_name
  ;

drop_library
  : 'DROP'  'LIBRARY'  ( 'IF'  'EXISTS'  )? library_name
  ;

drop_lockdown_profile
  : 'DROP'  'LOCKDOWN'  'PROFILE'  profile_name
  ;

drop_materialized_view
  : 'DROP'  'MATERIALIZED'  'VIEW'  ( 'IF'  'EXISTS'  )? ( schema '.' )? materialized_view
  ( 'PRESERVE'  'TABLE'  )?
  ;

drop_materialized_view_log
  : 'DROP'  'MATERIALIZED'  'VIEW'  'LOG'  ( 'IF'  'EXISTS'  )? 'ON'  ( schema '.' )? table
  ;

drop_materialized_zonemap
  : 'DROP'  'MATERIALIZED'  'ZONEMAP'  ( 'IF'  'EXISTS'  )? ( schema '.' )? zonemap_name
  ;

drop_mle_env
  : 'DROP'  'MLE'  'ENV'  ( 'IF'  'EXISTS'  )? ( schema '.')? name
  ;

drop_mle_module
  : 'DROP'  'MLE'  'MODULE'  ( 'IF'  'EXISTS'  )? ( schema '.')? module_name
  ;

drop_operator
  : 'DROP'  'OPERATOR'  ( 'IF'  'EXISTS'  )? ( schema '.' )? operator  'FORCE'? 
  ;

drop_outline
  : 'DROP'  'OUTLINE'  outline
  ;

drop_package
  : 'DROP'  'PACKAGE'  ( 'IF'  'EXISTS'  )?  'BODY'?   ( schema '.' )? package
  ;

drop_pluggable_database
  : 'DROP'  'PLUGGABLE'  'DATABASE'  pdb_name  'FORCE'? 
  (  (  'KEEP'  | 'INCLUDING'   ) 'DATAFILES'  )?
  ;

drop_pmem_filestore
  : 'DROP'  'PMEM'  'FILESTORE'  filestore_name
  ( 'FORCE'  'INCLUDING'  'CONTENTS'
   |  '('  'INCLUDING'  | 'EXCLUDING'   ')'  'CONTENTS'  )?
  ;

drop_procedure
  : 'DROP'  'PROCEDURE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? procedure
  ;

drop_profile
  : 'DROP'  'PROFILE'  profile  'CASCADE'? 
  ;

drop_property_graph
  : 'DROP'  'PROPERTY'  'GRAPH'  ( 'IF'  'EXISTS'  )? ( schema '.' )? graph_name
  ;

drop_restore_point
  : 'DROP'  'RESTORE'  'POINT'  restore_point ( 'FOR'  'PLUGGABLE'  'DATABASE'  pdb_name )?
  ;

drop_role
  : 'DROP'  'ROLE'  role
  ;

drop_rollback_segment
  : 'DROP'  'ROLLBACK'  'SEGMENT'  rollback_segment
  ;

drop_sequence
  : 'DROP'  'SEQUENCE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? sequence_name
  ;

drop_synonym
  : 'DROP'  ( 'PUBLIC') ? 'SYNONYM'  ( 'IF'  'EXISTS'  )? ( schema '.' )? synonym ( 'FORCE') ?
  ;

drop_table
  : 'DROP'  'TABLE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? table
  ( 'CASCADE'  'CONSTRAINTS'  )?  'PURGE'? 
  ;

drop_tablespace
  : 'DROP'  'TABLESPACE'  ( 'IF'  'EXISTS'  )? tablespace
  (  (  'DROP'  | 'KEEP'   ) 'QUOTA'  )?
  ( 'INCLUDING'  'CONTENTS'  (  (  'AND'  | 'KEEP'   ) 'DATAFILES'  )? ( 'CASCADE'  'CONSTRAINTS'  )? )?
  ;

drop_tablespace_set
  : 'DROP'  'TABLESPACE'  'SET'  tablespace_set
  (  (  'DROP'  | 'KEEP'   ) 'QUOTA'  )?
  ( 'INCLUDING'  'CONTENTS'  (  (  'AND'  | 'KEEP'   ) 'DATAFILES'  )? ( 'CASCADE'  'CONSTRAINTS'  )? )?
  ;

drop_trigger
  : 'DROP'  'TRIGGER'  ( 'IF'  'EXISTS'  )? ( schema '.' )? trigger
  ;

drop_type
  : 'DROP'  'TYPE'  ( 'IF'  'EXISTS'  )? ( schema '.' )? type_name ( 'FORCE'  | 'VALIDATE'  )?
  ;

drop_type_body
  : 'DROP'  'TYPE'  'BODY'  ( 'IF'  'EXISTS'  )? ( schema '.' )? type_name
  ;

drop_user
  : 'DROP'  'USER'  ( 'IF'  'EXISTS'  )? user  'CASCADE'? 
  ;

drop_view
  : 'DROP'  'VIEW'  ( 'IF'  'EXISTS'  )? ( schema '.' )? view ( 'CASCADE'  'CONSTRAINTS'  )?
  ;

explain_plan
  : 'EXPLAIN'  'PLAN'
   ( 'SET'  'STATEMENT_ID'  '=' string )?
  ( 'INTO'  ( schema '.' )? table (  '@'  dblink )? )?
  'FOR'  statement
  ;

flashback_database
  : 'FLASHBACK'   'STANDBY'?    'PLUGGABLE'?   'DATABASE'   database?
   (  'TO'   (   (  'SCN'  | 'TIMESTAMP'   ) expr
       | 'RESTORE'  'POINT'  restore_point
        )
   )
  |  (  'TO'  'BEFORE'   (   (  'SCN'  | 'TIMESTAMP'   ) expr
                | 'RESETLOGS'
                  )
     )
  ;

flashback_table
  : 'FLASHBACK'  'TABLE'
   ( schema '.' )? table
  ( ',' ( schema '.' )? table )*
  'TO'   (   (   (  'SCN'  | 'TIMESTAMP'   ) expr
       | 'RESTORE'  'POINT'  restore_point
        ) (  (  'ENABLE'  | 'DISABLE'   ) 'TRIGGERS'  )?
     | 'BEFORE'  'DROP'  ( 'RENAME'  'TO'  table )?
      )
  ;

grant
  : 'GRANT'
    (   (   (  grant_system_privileges | grant_schema_privileges | grant_object_privileges  )
      ( 'CONTAINER'  '='  (  'CURRENT'  | 'ALL'   ) )?  )
  | grant_roles_to_programs
   )
  ;

insert
  : 'INSERT'   hint?
   (  single_table_insert | multi_table_insert  )
  ;

lock_table
  : 'LOCK'  'TABLE'  ( schema '.' )?  (  table | view  )
  ( partition_extension_clause
  |  '@'  dblink
  )? ( ',' ( schema '.' )?  (  table | view  )
    ( partition_extension_clause
    |  '@'  dblink
    )?
  )*
  'IN'  lockmode 'MODE'
   ( 'NOWAIT'
   | 'WAIT'  integer
  )?
  ;

merge
  : 'MERGE'   hint?
  'INTO'  ( schema '.' )?  (  table | view  )  t_alias?
  'USING'   (  ( schema '.' )?  (  table | view  )
        |  '('  subquery  ')'
         )  t_alias?
  | values_clause
  'ON'   '('  condition  ')'
   merge_update_clause?
   merge_insert_clause?
   error_logging_clause?
   returning_clause?
  ;

noaudit_traditional
  : 'NOAUDIT'
    (  audit_operation_clause  auditing_by_clause?
  | audit_schema_object_clause
  | 'NETWORK'
   | 'DIRECT_PATH'  'LOAD'   auditing_by_clause?
   )
  ( 'WHENEVER'   'NOT'?   'SUCCESSFUL'  )?
  ( 'CONTAINER'  '='  (  'CURRENT'  | 'ALL'   ) )?
  ;

noaudit_unified
  : 'NOAUDIT'
    (  'POLICY'  policy (  (  'BY'  user ( ',' user)*  ) | by_users_with_roles )?
    ( 'WHENEVER'   'NOT'?   'SUCCESSFUL'  )?  )
  |
   (  'CONTEXT'  'NAMESPACE'  namespace 'ATTRIBUTES'  attribute ( ',' attribute )*
    ( ',' 'CONTEXT'  'NAMESPACE'  namespace 'ATTRIBUTES'  attribute ( ',' attribute )* )*
    ( 'BY'  user ( ',' user)* )?
   )
  ;

purge
  : 'PURGE'
    (  'TABLE'  table
  | 'INDEX'  index
  | 'TABLESPACE'  tablespace ( 'USER'  username )?
  | 'TABLESPACE'  'SET'  tablespace_set ( 'USER'  username )?
  | 'RECYCLEBIN'
   | 'DBA_RECYCLEBIN'
    )
  ;

rename
  : 'RENAME'  old_name 'TO'  new_name
  ;

revoke
  : 'REVOKE'
    (   (  revoke_system_privileges | revoke_schema_privileges | revoke_object_privileges  )
    ( 'CONTAINER'  '='  (  'CURRENT'  | 'ALL'   ) )?  )
  | revoke_roles_from_programs
  ;

rollback
  : 'ROLLBACK'   'WORK'? 
  ( 'TO'   'SAVEPOINT'?   savepoint
  | 'FORCE'  string
  )?
  ;

savepoint
  : 'SAVEPOINT'  savepoint
  ;

select
  : subquery  for_update_clause?
  ;

set_constraints
  : 'SET'   (  'CONSTRAINT'  | 'CONSTRAINTS'   )
   (  constraint ( ',' constraint )*
  | 'ALL'
    )
   (  'IMMEDIATE'  | 'DEFERRED'   )
  ;

set_role
  : 'SET'  'ROLE'
    (  role ( 'IDENTIFIED'  'BY'  password )?
    ( ',' role ( 'IDENTIFIED'  'BY'  password )? )*
  | 'ALL'  ( 'EXCEPT'  role ( ',' role )* )?
  | 'NONE'
    )
  ;

set_transaction
  : 'SET'  'TRANSACTION'
    (   (  'READ'   (  'ONLY'  | 'WRITE'   )
    | 'ISOLATION'  'LEVEL'
        (  'SERIALIZABLE'  | 'READ'  'COMMITTED'   )
    | 'USE'  'ROLLBACK'  'SEGMENT'  rollback_segment
     ) ( 'NAME'  string )?
  | 'NAME'  string
   )
  ;

truncate_cluster
  : 'TRUNCATE'  'CLUSTER'  ( schema '.')? cluster
  (  ( 'DROP'  | 'REUSE'  ) 'STORAGE'  )?
  ;

truncate_table
  : 'TRUNCATE'  'TABLE'  ( schema '.')? table
  (  ( 'PRESERVE'  | 'PURGE'  ) 'MATERIALIZED'  'VIEW'  'LOG'  )?
  (  ( 'DROP'   'ALL'?   | 'REUSE'  ) 'STORAGE'  )?  'CASCADE'? 
  ;

update
  : 'UPDATE'   hint?
   (  dml_table_expression_clause
  | 'ONLY'   '(' dml_table_expression_clause ')'
   )  t_alias?
  update_set_clause
   from_clause?
   where_clause?
   order_by_clause?
   returning_clause?
  error_logging_clause?
  ;


abs
  : 'ABS'  '(' n ')'
  ;

acos
  : 'ACOS'  '(' n ')'
  ;

add_months
  : 'ADD_MONTHS'  '(' date',' integer ')'
  ;

aggregate_function
  : Aggregate functions return a single result row based on groups of rows',' rather than on single
  rows.
  ;

analytic_function
  : analytic_function '('  arguments?  ')'  'OVER'   (  window_name |  '(' analytic_clause ')'  )
  ;

any_value
  : 'ANY_VALUE'   '('  ( 'DISTINCT'  | 'ALL'  )? expr  ')'
  ;

approx_count
  : 'APPROX_COUNT'   '('   '('  expr ( ',' expr 'MAX_ERROR' )* ')'   ')'
  ;

approx_count_distinct
  : 'APPROX_COUNT_DISTINCT'  '(' expr ')'
  ;

approx_count_distinct_agg
  : 'APPROX_COUNT_DISTINCT_AGG'  '(' detail ')'
  ;

approx_count_distinct_detail
  : 'APPROX_COUNT_DISTINCT_DETAIL'  '(' expr ')'
  ;

approx_median
  : 'APPROX_MEDIAN'  '('  expr  'DETERMINISTIC'?   ( ','  (  'ERROR_RATE' | 'CONFIDENCE'  ) )?  ')'
  ;

approx_percentile
  : 'APPROX_PERCENTILE'  '('  expr  'DETERMINISTIC'?   ( ','  (  'ERROR_RATE' | 'CONFIDENCE'  ) )?  ')'
  'WITHIN'  'GROUP'   '('  'ORDER'  'BY'  expr ( 'DESC'  | 'ASC'  )?  ')'
  ;

approx_percentile_agg
  : 'APPROX_PERCENTILE_AGG'  '(' expr ')'
  ;

approx_percentile_detail
  : 'APPROX_PERCENTILE_DETAIL'  '('  expr  'DETERMINISTIC'?    ')'
  ;

approx_rank
  : 'APPROX_RANK'   '('  expr ( 'PARTITION'  'BY'  partition_by_clause )? ( 'ORDER'  'BY'  order_by_clause 'DESC') ?  ')'
  ;

approx_sum
  : 'APPROX_SUM'   '('  expr ( ',' expr 'MAX_ERROR' )* ')'
  ;

ascii
  : 'ASCII'  '(' char ')'
  ;

asciistr
  : 'ASCIISTR'  '(' char ')'
  ;

asin
  : 'ASIN'  '(' n ')'
  ;

atan
  : 'ATAN'  '(' n ')'
  ;

atan2
  : ATAN2 '(' n1 ',' n2 ')'
  ;

avg
  : 'AVG'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

bfilename
  : 'BFILENAME'  '(' 'directory'',' 'filename' ')'
  ;

bin_to_num
  : 'BIN_TO_NUM'  '(' expr ( ',' expr )*  ')'
  ;

bitand
  : 'BITAND'  '(' expr1',' expr2 ')'
  ;

bit_and_agg
  : 'BIT_AND_AGG'   '('  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE') ? expr  ')'
  ;

bitmap_bit_position
  : 'BITMAP_BIT_POSITION'   '('  expr  ')'
  ;

bitmap_bucket_number
  : 'BITMAP_BUCKET_NUMBER'   '('  expr  ')'
  ;

bitmap_construct_agg
  : 'BITMAP_CONSTRUCT_AGG'   '('  expr  ')'
  ;

bitmap_count
  : 'BITMAP_COUNT'   '('  expr  ')'
  ;

bitmap_or_agg
  : 'BITMAP_OR_AGG'   '('  expr  ')'
  ;

bit_or_agg
  : 'BIT_OR_AGG'   '('  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE') ? expr  ')'
  ;

bit_xor_agg
  : 'BIT_XOR_AGG'   '('  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE') ? expr  ')'
  ;

boolean_and_agg
  : 'BOOLEAN_AND_AGG'   '('  ( 'DISTINCT'  | 'ALL'  )? boolean_expr  ')'
  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

boolean_or_agg
  : 'BOOLEAN_OR_AGG'   '('  ( 'DISTINCT'  | 'ALL'  )? boolean_expr  ')'
  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

cardinality
  : 'CARDINALITY'  '(' nested_table ')'
  ;

cast
  : 'CAST'  '('  (  expr | 'MULTISET'   '(' subquery ')'   ) 'AS'  type_name
  ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
  ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

ceil_datetime
  : 'CEIL'   '('  datetimes ( ',' fmt )?  ')'
  ;

ceil_interval
  : 'CEIL'   '('  interval ( ',' fmt )?  ')'
  ;

ceil_number
  : 'CEIL'  '(' n ')'
  ;

chartorowid
  : 'CHARTOROWID'  '(' char ')'
  ;

checksum
  : 'CHECKSUM'   '('  ( 'DISTINCT'  | 'ALL'  )? expr  ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

chr
  : 'CHR'  '(' n ( 'USING'  'NCHAR_CS'  )? ')'
  ;

cluster_details_aggregate
  : 'CLUSTER_DETAILS'   '('  ( schema '.' )? model
  ( ',' cluster_id ( ',' top'N'  )? )? ( 'DESC'  | 'ASC'  | 'ABS'  )?
  mining_attribute_clause  ')'
  ;

cluster_details_analytic
  : 'CLUSTER_DETAILS'   '('  'INTO'  n
  ( ',' cluster_id ( ',' top'N'  )? )? ( 'DESC'  | 'ASC'  | 'ABS'  )?
  mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

cluster_distance_aggregate
  : 'CLUSTER_DISTANCE'   '('  ( schema '.' )? model ( ',' cluster_id )? mining_attribute_clause  ')'
  ;

cluster_distance_analytic
  : 'CLUSTER_DISTANCE'   '('  'INTO'  n ( ',' cluster_id)? mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('   window_name?  mining_analytic_clause  ')'   )
  ;

cluster_id_aggregate
  : 'CLUSTER_ID'   '('  ( schema '.' )? model mining_attribute_clause  ')'
  ;

cluster_id_analytic
  : 'CLUSTER_ID'   '('  'INTO'  n mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

cluster_probability_aggregate
  : 'CLUSTER_PROBABILITY'   '('  ( schema '.' )? model ( ',' cluster_id )? mining_attribute_clause  ')'
  ;

cluster_probability_analytic
  : 'CLUSTER_PROBABILITY'   '('  'INTO'  n ( ',' cluster_id)? mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

cluster_set_aggregate
  : 'CLUSTER_SET'   '('  ( schema '.' )? model ( ',' top'N'  ( ',' cutoff )? )? mining_attribute_clause  ')'
  ;

cluster_set_analytic
  : 'CLUSTER_SET'   '('  'INTO'  n ( ',' top'N'  ( ',' cutoff)? )? mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

coalesce
  : 'COALESCE'  '(' expr ( ',' expr )* ')'
  ;

collation
  : 'COLLATION'  '(' expr ')'
  ;

collect
  : 'COLLECT'  '('  ( 'DISTINCT'  | 'UNIQUE'  )? column ( 'ORDER'  'BY'  expr )?  ')'
  ;

compose
  : 'COMPOSE'  '(' char ')'
  ;

con_dbid_to_id
  : 'CON_DBID_TO_ID'  '(' container_dbid ')'
  ;

con_guid_to_id
  : 'CON_GUID_TO_ID'  '(' container_guid ')'
  ;

con_id_to_con_name
  : 'CON_ID_TO_CON_NAME'  '(' container_guid ')'
  ;

con_id_to_dbid
  : 'CON_ID_TO_DBID'  '(' container_guid ')'
  ;

con_id_to_guid
  : 'CON_ID_TO_GUID'  '(' container_guid ')'
  ;

con_id_to_uid
  : 'CON_ID_TO_UID'  '(' container_guid ')'
  ;

con_name_to_id
  : 'CON_NAME_TO_ID'  '(' container_name ')'
  ;

con_uid_to_id
  : 'CON_UID_TO_ID'  '(' container_uid ')'
  ;

concat
  : 'CONCAT'  '(' char1',' char2 ')'
  ;

convert
  : 'CONVERT'  '(' char',' dest_char_set( ',' source_char_set )? ')'
  ;

corr
  : 'CORR'  '(' expr1',' expr2 ')'  ( 'OVER'   (  window_name |  '('  mining_analytic_clause ')'   ) )?
  ;

corr_k_corr_s
    : (  'CORR_K'  | 'CORR_S'   )
   '(' expr1',' expr2
  ( ','  (  'COEFFICIENT'
     | 'ONE_SIDED_SIG'
     | 'ONE_SIDED_SIG_POS'
     | 'ONE_SIDED_SIG_NEG'
     | 'TWO_SIDED_SIG'
      )
  )?
   ')'
  ;

cos
  : 'COS'  '(' n ')'
  ;

cosh
  : 'COSH'  '(' n ')'
  ;

cosine_distance
  : 'COSINE_DISTANCE'   '('  expr1',' expr2  ')'
  ;

count
  : 'COUNT'  '('  (  * | ( 'DISTINCT'  | 'ALL'  )? expr  ) ')'
  ( 'OVER'   (  window_name |  '(' mining_analytic_clause ')'   ) )?
  ;

covar_pop
  : 'COVAR_POP'  '(' expr1',' expr2 ')'
  ( 'OVER'   (  window_name |  '(' mining_analytic_clause ')'   ) )?
  ;

covar_samp
  : 'COVAR_SAMP'  '(' expr1',' expr2 ')'
  ( 'OVER'   (  window_name |  '(' mining_analytic_clause ')'   ) )?
  ;

cube_table
  : 'CUBE_TABLE'
    '('  '  (  schema '.'cube (  ( 'HIERARCHY'  | 'HRR'  ) dimension hierarchy )*
      | schema '.'dimension (  ( 'HIERARCHY'  | 'HRR'  ) dimension? hierarchy )?
       )
    '
   ')'
  ;

cume_dist_aggregate
  : 'CUME_DIST'  '(' expr( ','expr )* ')'  'WITHIN'  'GROUP'
    '(' 'ORDER'  'BY'  expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ',' expr ( 'DESC'  | 'ASC'  )?
    ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
   ')'
  ;

cume_dist_analytic
  : 'CUME_DIST'  '('  ')'
  'OVER'
    (  window_name |  '('   (  window_name? | query_partition_clause?  ) order_by_clause ')'
   )
  ;

current_date
  : 'CURRENT_DATE'
   ;

current_timestamp
  : 'CURRENT_TIMESTAMP'  (  '(' precision ')'  )?
  ;

cv
  : 'CV'  '('  dimension_column?  ')'
  ;

dataobj_to_mat_partition
  : 'DATAOBJ_TO_MAT_PARTITION'  '('  table',' partition_id  ')'
  ;

dataobj_to_partition
  : 'DATAOBJ_TO_PARTITION'  '('  table',' partition_id  ')'
  ;

dbtimezone
  : 'DBTIMEZONE'
   ;

decode
  : 'DECODE'  '(' expr',' search',' result ( ',' search',' result )* ( ',' default )? ')'
  ;

decompose
  : 'DECOMPOSE'  '('  string ( ','  (  'CANONICAL' | 'COMPATIBILITY'  ) )?  ')'
  ;

dense_rank_aggregate
  : 'DENSE_RANK'  '(' expr ( ',' expr )* ')'  'WITHIN'  'GROUP'
    '(' 'ORDER'  'BY'  expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ','expr ( 'DESC'  | 'ASC'  )?
    ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
   ')'
  ;

dense_rank_analytic
  : 'DENSE_RANK'  '('   ')'  'OVER'
    (  window_name
  |  '('  (  window_name? | query_partition_clause?  ) order_by_clause  ')'
   )
  ;

depth
  : 'DEPTH'  '(' correlation_integer ')'
  ;

deref
  : 'DEREF'  '(' expr ')'
  ;

domain_check
  : 'DOMAIN_CHECK'  '('  domain_name','  '('  expr  ')' ( ','expr )*  ')'
  ;

domain_check_type
  : 'DOMAIN_CHECK_TYPE'  '('  domain_name','  '('  expr  ')' ( ','expr )*  ')'
  ;

domain_display
  : 'DOMAIN'  'DISPLAY'  '('  domain_name','  '('  expr  ')' ( ','expr )*  ')'
  ;

domain_name
  : 'DOMAIN_NAME'  '('  domain_name','  '('  expr  ')' ( ','expr )*  ')'
  ;

domain_order
  : 'DOMAIN_ORDER'  '('  domain_name','  '('  expr  ')' ( ','expr )*  ')'
  ;

dump
  : 'DUMP'  '(' expr( ',' return_fmt ( ',' start_position ( ',' length )? )? )? ')'
  ;

element_number
  : 'ELEMENT_NUMBER'   '('  element_reference  ')'
  ;

empty_blob_empty_clob
    : (  'EMPTY_BLOB'  | 'EMPTY_CLOB'   ) '('   ')'
  ;

every
  : 'EVERY'   '('  ( 'DISTINCT'  | 'ALL'  )? boolean_expr  ')'
  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

existsnode
  : 'EXISTSNODE'  '(' XMLType_instance',' XPath_string ( ',' namespace_string )? ')'
  ;

exp
  : 'EXP'  '(' n ')'
  ;

extract_datetime
  : 'EXTRACT'  '('   (  'YEAR'
            | 'MONTH'
            | 'DAY'
            | 'HOUR'
            | 'MINUTE'
            | 'SECOND'
            | 'TIMEZONE_HOUR'
            | 'TIMEZONE_MINUTE'
            | 'TIMEZONE_REGION'
            | 'TIMEZONE_ABBR'
             )
           'FROM'   (  expr  )
          ')'
  ;

extract_xml
  : 'EXTRACT'  '(' XMLType_instance',' XPath_string ( ',' namespace_string )? ')'
  ;

extractvalue
  : 'EXTRACTVALUE'  '(' XMLType_instance',' XPath_string ( ',' namespace_string )? ')'
  ;

feature_compare
  : 'FEATURE_COMPARE'   '('  ( schema '.' )? model
  mining_attribute_clause 'AND'  mining_attribute_clause  ')'
  ;

feature_details_aggregate
  : 'FEATURE_DETAILS'   '('  ( schema '.' )? model
  ( ',' feature_id ( ',' top'N'  )? )? ( 'DESC'  | 'ASC'  | 'ABS'  )?
  mining_attribute_clause  ')'
  ;

feature_details_analytic
  : 'FEATURE_DETAILS'   '('  'INTO'  n
  ( ',' feature_id ( ',' top'N'  )? )? ( 'DESC'  | 'ASC'  | 'ABS'  )?
  mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

feature_id_aggregate
  : 'FEATURE_ID'  '('  ( schema '.' )? model mining_attribute_clause  ')'
  ;

feature_id_analytic
  : 'FEATURE_ID'   '('  'INTO'  n mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

feature_set_aggregate
  : 'FEATURE_SET'   '('  ( schema '.' )? model ( ',' top'N'  ( ',' cutoff )? )? mining_attribute_clause  ')'
  ;

feature_set_analytic
  : 'FEATURE_SET'   '('  'INTO'  n ( ',' top'N'  ( ',' cutoff )? )? mining_attribute_clause  ')'
  'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

feature_value_aggregate
  : 'FEATURE_VALUE'   '('  ( schema '.' )? model ( ',' feature_id )? mining_attribute_clause  ')'
  ;

feature_value_analytic
  : 'FEATURE_VALUE'   '('  'INTO'  n ( ',' feature_id )? mining_attribute_clause  ')'
  'OVER'   (  window_name |  window_name?  mining_analytic_clause  )
  ;

first
  : aggregate_function
  'KEEP'
    '(' 'DENSE_RANK'  'FIRST'  'ORDER'  'BY'
    expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ',' expr ( 'DESC'  | 'ASC'  )?
    ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
   ')'
  ( 'OVER'   (  window_name |  '('  window_name?  query_partition_clause ')'   ) )?
  ;

first_value
  : 'FIRST_VALUE'
    (   '(' expr ')'  (  ( 'RESPECT'  | 'IGNORE'  ) 'NULLS'  )?
  |  '(' expr (  ( 'RESPECT'  | 'IGNORE'  ) 'NULLS'  )? ')'
   )
  'OVER'   (  window_name |  '(' analytic_clause ')'   )
  ;

floor_datetime
  : 'FLOOR'   '('  datetimes ( ',' fmt )?  ')'
  ;

floor_interval
  : 'FLOOR'   '('  interval ( ',' fmt )?  ')'
  ;

floor_number
  : 'FLOOR'  '(' n ')'
  ;

from_tz
  : 'FROM_TZ'   '(' timestamp_value',' time_zone_value ')'
  ;

from_vector
  : 'FROM_VECTOR'
    '('  expr ( 'RETURNING'   '('  'CLOB'  | VARCHAR2 (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  )?  ')'  )?  ')'
  ;

greatest
  : 'GREATEST'  '(' expr ( ',' expr )* ')'
  ;

group_id
  : 'GROUP_ID'  '('   ')'
  ;

grouping
  : 'GROUPING'  '('   (  expr | c_alias  )  ')'
  ;

grouping_id
  : 'GROUPING_ID'  '('   (  expr | c_alias  ) ( ','  (  expr | c_alias  ) )* ')'
  ;

hextoraw
  : 'HEXTORAW'  '(' char ')'
  ;

initcap
  : 'INITCAP'  '(' char ')'
  ;

inner_product
  : 'INNER_PRODUCT'   '('  expr1 ',' expr2  ')'
  ;

instr
    : (  'INSTR'
   | 'INSTRB'
   | 'INSTRC'
   | INSTR2
  | INSTR4
   )
   '(' string ',' substring ( ',' position ( ',' occurrence )? )? ')'
  ;

iteration_number
  : 'ITERATION_NUMBER'
   ;

is_uuid
  : 'IS_UUID'  '('  uuid_string  ')'
  ;

json_array
  : 'JSON_ARRAY'
    '('  JSON_ARRAY_content  ')'  | 'JSON'   JSON_ARRAY_content?
  ;

json_arrayagg
  : 'JSON_ARRAYAGG'
    '('  expr ( 'FORMAT'  'JSON'  )?  order_by_clause?
   JSON_on_null_clause?   JSON_returning_clause?
   'STRICT'?    ')'
  ;

json_constructor
  : 'JSON_CONSTRUCTOR'   '('  expr  ')'
  ;

json_dataguide
  : 'JSON_DATAGUIDE'   '('  expr ( ',' format ( ',' flag )? )?  ')'
  ;

json_mergepatch
  : 'JSON_MERGEPATCH'
    '('  JSON_target_expr ',' JSON_patch_expr  JSON_returning_clause?   'PRETTY'?    'ASCII'? 
   'TRUNCATE'?    JSON_on_error_clause?   ')'
  ;

json_object
  : 'JSON_OBJECT'
    '('  JSON_OBJECT_content  ')'  | 'JSON'   (  JSON_OBJECT_content  )
  ;

json_objectagg
  : 'JSON_OBJECTAGG'
    '('   'KEY'?   key_expr 'VALUE'  val_expr ( 'FORMAT'  'JSON'  )?
   JSON_on_null_clause?   JSON_returning_clause?
   'STRICT'?   ( 'WITH'  'UNIQUE'  'KEYS'  )?  ')'
  ;

json_query
  : 'JSON_QUERY'
    '('  expr ( 'FORMAT'  'JSON'  )? ',' JSON_basic_path_expression
   JSON_passing_clause?
   JSON_query_returning_clause?
   JSON_query_wrapper_clause?
   JSON_query_quotes_clause?
   JSON_query_on_error_clause?
   JSON_query_on_empty_clause?
   JSON_query_on_mismatch_clause?
  ( 'TYPE'   '('   (  'STRICT'  | 'LAX'   )  ')'  )?
   ')'
  ;

json_scalar
  : 'JSON_SCALAR'
    '('  expr ( 'SQL'  | 'JSON'  )? ( 'NULL'  'ON'  'NULL'  )? ( 'NULL'  'ON'  'ERROR'  )? ( 'ERROR'  'ON'  'ERROR'  )?
  ( 'EMPTY'  'STRING'  'ON'  'NULL'  )?  ')'
  ;

json_serialize
  : 'JSON_SERIALIZE'
    '('  expr  JSON_returning_clause?   'PRETTY'?    'ASCII'?    'ORDERED'?   'TRUNCATE'? 
  (  (  'NULL'  | 'ERROR'  |  '('  'EMPTY'   (  'ARRAY'  | 'OBJECT'   )  ')'   ) 'ON'  'ERROR'  )?
   ')'
  ;

json_table
  : 'JSON_TABLE'
    '('  expr ( 'FORMAT'  'JSON'  )? ( ',' JSON_basic_path_expression )?
   JSON_table_on_error_clause?
  ( 'TYPE'   '('   (  'STRICT'  | 'LAX'   )  ')'  )?
  JSON_columns_clause  ')'
  ;

json_transform
  : 'JSON_TRANSFORM'   '('  input_expr ',' operation ( ',' operation )*
  ( 'TYPE'   '('   (  'STRICT'  | 'LAX'   )  ')'  )?
   JSON_passing_clause?
   JSON_TRANSFORM_returning_clause?   ')'
  ;

json_type_constructor
  : 'JSON'   '('  expr  ')'
  ;

json_value
  : 'JSON_VALUE'
    '('  expr ( 'FORMAT'  'JSON'  )? ( ',' JSON_basic_path_expression )?  JSON_passing_clause?
   JSON_value_returning_clause?   JSON_value_on_error_clause?
   JSON_value_on_empty_clause?   JSON_value_on_mismatch_clause?
  ( 'TYPE'   '('   (  'STRICT'  | 'LAX'   )  ')'  )?
   ')'
  ;

kurtosis_pop
  : 'KURTOSIS_POP'   '('  (  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE'  ) )? expr  ')'
  ;

kurtosis_samp
  : 'KURTOSIS_SAMP'   '('  (  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE'  ) )? x expr  ')'
  ;

l1-distance
  : L1_'DISTANCE'   '('  expr1 ',' expr2  ')'
  ;

l2-distance
  : L2_'DISTANCE'   '('  expr1 ',' expr2  ')'
  ;

lag
  : 'LAG'
    (   '('  value_expr ( ',' offset ( ',' default)? )? ')'  (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )?
  |  '('  value_expr (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )? ( ',' offset ( ',' default)? )?  ')'
   )
  'OVER'   (  window_name
       |  '('  (  window_name? | query_partition_clause?  ) order_by_clause  ')'
        )
  ;

last
  : aggregate_function 'KEEP'
    '(' 'DENSE_RANK'  'LAST'  'ORDER'  'BY'
    expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ',' expr ( 'DESC'  | 'ASC'  )?
    ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
   ')'
  ( 'OVER'   (  window_name |  '('   window_name?  query_partition_clause  ')'   )
  )?
  ;

last_day
  : 'LAST_DAY'  '(' date ')'
  ;

last_value
  : 'LAST_VALUE'
   (  '(' expr ')'  (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )?
  |  '(' expr (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )? ')'
  'OVER'   (  window_name |  '(' analytic_clause ')'   )
)
  ;

lead
  : 'LEAD'
    (   '('  value_expr ( ',' offset ( ',' default)? )?  ')'  (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )?
  |  '('  value_expr (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )? ( ',' offset ( ',' default)? )?  ')'
   )
  'OVER'   (  window_name
       |  '('  (  window_name? | query_partition_clause?  ) order_by_clause  )  ')'
  ;

least
  : 'LEAST'  '(' expr ( ',' expr )* ')'
  ;

length
    : (  'LENGTH'
   | 'LENGTHB'
   | 'LENGTHC'
   | LENGTH2
  | LENGTH4
   )
   '(' char ')'
  ;

listagg
  : 'LISTAGG'  '('  ( 'ALL'  | 'DISTINCT'  )? measure_expr
  ( ',' 'delimiter')? listagg_overflow_clause?  ')'
  ( 'WITHIN'  'GROUP'  order_by_clause )?
  ( 'OVER'   (  window_name |  '('   window_name?  query_partition_clause  ) ')'  )?
  ;

ln
  : 'LN'  '(' n ')'
  ;

lnnvl
  : 'LNNVL'  '(' condition ')'
  ;

localtimestamp
  : 'LOCALTIMESTAMP'  (  '(' timestamp_precision ')'  )?
  ;

log
  : 'LOG'  '(' n2',' n1 ')'
  ;

lower
  : 'LOWER'  '(' char ')'
  ;

lpad
  : 'LPAD'  '(' expr1',' n ( ',' expr2 )? ')'
  ;

ltrim
  : 'LTRIM'  '(' char ( ',' set )? ')'
  ;

make_ref
  : 'MAKE_REF'  '('  (  table | view  ) ',' key ( ',' key )* ')'
  ;

matchnum
  : 'MATCHNUM'  '('  ')'
  ;

max
  : 'MAX'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

median
  : 'MEDIAN'  '(' expr ')'  ( 'OVER'   (  window_name |  '('  window_name?  query_partition_clause  ) ')'  )?
  ;

min
  : 'MIN'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

mod
  : 'MOD'  '(' n2',' n1 ')'
  ;

months_between
  : 'MONTHS_BETWEEN'  '(' date1',' date2 ')'
  ;

nanvl
  : 'NANVL'  '(' n2',' n1 ')'
  ;

nchr
  : 'NCHR'  '(' number ')'
  ;

new_time
  : 'NEW_TIME'  '(' date',' timezone1',' timezone2 ')'
  ;

next_day
  : 'NEXT_DAY'  '(' date',' char ')'
  ;

nls_charset_decl_len
  : 'NLS_CHARSET_DECL_LEN'  '(' byte_count',' char_set_id ')'
  ;

nls_charset_id
  : 'NLS_CHARSET_ID'  '(' string ')'
  ;

nls_charset_name
  : 'NLS_CHARSET_NAME'  '(' number ')'
  ;

nls_collation_id
  : 'NLS_COLLATION_ID'  '(' expr ')'
  ;

nls_collation_name
  : 'NLS_COLLATION_NAME'  '(' expr ( ',' flag )? ')'
  ;

nls_initcap
  : 'NLS_INITCAP'  '(' char ( ',' 'nlsparam' )? ')'
  ;

nls_lower
  : 'NLS_LOWER'  '(' char ( ',' 'nlsparam' )? ')'
  ;

nls_upper
  : 'NLS_UPPER'  '(' char ( ',' 'nlsparam' )? ')'
  ;

nlssort
  : 'NLSSORT'  '(' char ( ',' 'nlsparam' )? ')'
  ;

nth_value
  : 'NTH_VALUE'  '(' measure_expr',' n ')'
   ( 'FROM'   (  'FIRST'  | 'LAST'   ) )? (  (  'RESPECT'  | 'IGNORE'   ) 'NULLS'  )?
   'OVER'   (  window_name | analytic_clause  )
  ;

ntile
  : 'NTILE'  '(' expr ')'  'OVER'   (  window_name
   |  (  window_name? | query_partition_clause?  ) order_by_clause
   )
  ;

nullif
  : 'NULLIF'  '(' expr1',' expr2 ')'
  ;

numtodsinterval
  : 'NUMTODSINTERVAL'  '(' n',' 'interval_unit' ')'
  ;

numtoyminterval
  : 'NUMTOYMINTERVAL'  '(' n',' 'interval_unit' ')'
  ;

nvl
  : 'NVL'  '(' expr1',' expr2 ')'
  ;

nvl2
  : NVL2 '(' expr1',' expr2',' expr3 ')'
  ;

ora_dm_partition_name
  : 'ORA_DM_PARTITION_NAME'   '('  ( schema '.' )? model mining_attribute_clause  ')'
  ;

ora_dst_affected
  : 'ORA_DST_AFFECTED'  '(' datetime_expr ')'
  ;

ora_dst_convert
  : 'ORA_DST_CONVERT'  '(' datetime_expr ( ',' integer ( ',' integer )? )? ')'
  ;

ora_dst_error
  : 'ORA_DST_ERROR'  '(' datetime_expr ')'
  ;

ora_hash
  : 'ORA_HASH'  '(' expr ( ',' max_bucket ( ',' seed_value )? )? ')'
  ;

ora_invoking_user
  : 'ORA_INVOKING_USER'
   ;

ora_invoking_userid
  : 'ORA_INVOKING_USERID'
   ;

path
  : 'PATH'  '(' correlation_integer ')'
  ;

path_name
  : 'PATH_NAME'  '('  ')'
  ;

percent_rank_aggregate
  : 'PERCENT_RANK'  '(' expr ( ',' expr )* ')'  'WITHIN'  'GROUP'
     '(' 'ORDER'  'BY'
    expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ',' expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
    ')'
  ;

percent_rank_analytic
  : 'PERCENT_RANK'  '('   ')'
   'OVER'   (  window_name
   |  (  window_name? |  '(' query_partition_clause?  ) order_by_clause  ')'
   )
  ;

percentile_cont
  : 'PERCENTILE_CONT'  '(' expr ')'  'WITHIN'  'GROUP'
     '(' 'ORDER'  'BY'  expr ( 'DESC'  | 'ASC'  )? ')'
   ( 'OVER'   (  window_name |  '('   window_name?  query_partition_clause  ')'   )
   )?
  ;

percentile_disc
  : 'PERCENTILE_DISC'  '(' expr ')'  'WITHIN'  'GROUP'
     '(' 'ORDER'  'BY'  expr ( 'DESC'  | 'ASC'  )? ')'
   ( 'OVER'   (  window_name |  '('  window_name?  query_partition_clause ')'   )
   )?
  ;

power
  : 'POWER'  '(' n2',' n1 ')'
  ;

powermultiset
  : 'POWERMULTISET'  '(' expr ')'
  ;

powermultiset_by_cardinality
  : 'POWERMULTISET_BY_CARDINALITY'  '(' expr',' cardinality ')'
  ;

prediction_aggregate
  : 'PREDICTION'   '('   grouping_hint?  ( schema '.' )? model
    cost_matrix_clause?  mining_attribute_clause  ')'
  ;

prediction_analytic
  : 'PREDICTION'   '('   '('  'OF'  'ANOMALY'  | 'FOR'  expr  ')'   cost_matrix_clause?  mining_attribute_clause  ')'
   'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

prediction_bounds
  : 'PREDICTION_BOUNDS'   '('  ( schema '.')? model ( ',' confidence_level ( ',' class_value)? )?
   mining_attribute_clause  ')'
  ;

prediction_cost_aggregate
  : 'PREDICTION_COST'   '('  ( schema '.' )? model ( ',' class )? cost_matrix_clause mining_attribute_clause  ')'
  ;

prediction_cost_analytic
  : 'PREDICTION_COST'   '('   '('  'OF'  'ANOMALY'  | 'FOR'  expr  ')'  ( ',' class )?
   cost_matrix_clause mining_attribute_clause  ')'
   'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

prediction_details_aggregate
  : 'PREDICTION_DETAILS'   '('  ( schema '.' )? model
   ( ',' class_value ( ',' top'N'  )? )? ( 'DESC'  | 'ASC'  | 'ABS'  )?
   mining_attribute_clause  ')'
  ;

prediction_details_analytic
  : 'PREDICTION_DETAILS'   '('   '('  'OF'  'ANOMALY'  | 'FOR'  expr  ')'  ( ',' class_value ( ',' top'N'  )? )?
   ( 'DESC'  | 'ASC'  | 'ABS'  )? mining_attribute_clause  ')'
   'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

prediction_probability_aggregate
  : 'PREDICTION_PROBABILITY'   '('  ( schema '.' )? model ( ',' class )? mining_attribute_clause  ')'
  ;

prediction_probability_analytic
  : 'PREDICTION_PROBABILITY'   '('   '('  'OF'  'ANOMALY'  | 'FOR'  expr  ')'  ( ',' class )?
   mining_attribute_clause  ')'
   'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

prediction_set_aggregate
  : 'PREDICTION_SET'   '('  ( schema '.' )? model ( ',' best'N'  ( ',' cutoff )? )?
    cost_matrix_clause?  mining_attribute_clause  ')'
  ;

prediction_set_analytic
  : 'PREDICTION_SET'   '('   '('  'OF'  'ANOMALY'  | 'FOR'  expr  ')'  ( ',' best'N'  ( ',' cutoff )? )?
    cost_matrix_clause?  mining_attribute_clause  ')'
   'OVER'   (  window_name |  '('  window_name?  mining_analytic_clause ')'   )
  ;

presentnnv
  : 'PRESENTNNV'  '(' cell_reference',' expr1',' expr2 ')'
  ;

presentv
  : 'PRESENTV'  '(' cell_reference',' expr1',' expr2 ')'
  ;

previous
  : 'PREVIOUS'  '(' cell_reference ')'
  ;

rank_aggregate
  : 'RANK'  '(' expr ( ',' expr )* ')'  'WITHIN'  'GROUP'
     '(' 'ORDER'  'BY'
    expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   ( ',' expr ( 'DESC'  | 'ASC'  )?
   ( 'NULLS'   (  'FIRST'  | 'LAST'   ) )?
   )*
    ')'
  ;

rank_analytic
  : 'RANK'  '('   ')'
   'OVER'   (  window_name
   |  (   '(' window_name? | query_partition_clause? ')'   ) order_by_clause
   )
  ;

ratio_to_report
  : 'RATIO_TO_REPORT'  '(' expr ')'
   'OVER'   (  window_name |  '('  window_name?  query_partition_clause ')'   )
  ;

rawtohex
  : 'RAWTOHEX'  '(' raw ')'
  ;

rawtonhex
  : 'RAWTONHEX'  '(' raw ')'
  ;

raw_to_uuid
  : 'RAW_TO_UUID'  '('  uuid_string  ')'
  ;

ref
  : 'REF'   '(' correlation_variable ')'
  ;

reftohex
  : 'REFTOHEX'   '(' expr ')'
  ;

regexp_count
  : 'REGEXP_COUNT'   '(' source_char',' pattern ( ',' position ( ',' match_param)? )? ')'
  ;

regexp_instr
  : 'REGEXP_INSTR'   '('  source_char',' pattern
   ( ',' position
   ( ',' occurrence
   ( ',' return_opt
   ( ',' match_param
   ( ',' subexpr )?
   )?
   )?
   )?
   )?
    ')'
  ;

regexp_replace
  : 'REGEXP_REPLACE'   '('  source_char',' pattern
   ( ',' replace_string
   ( ',' position
   ( ',' occurrence
   ( ',' match_param )?
   )?
   )?
   )?
    ')'
  ;

regexp_substr
  : 'REGEXP_SUBSTR'   '('  source_char',' pattern
   ( ',' position
   ( ',' occurrence
   ( ',' match_param
   ( ',' subexpr )?
   )?
   )?
   )?
    ')'
  ;

regr_functions
    : (  'REGR_SLOPE'
   | 'REGR_INTERCEPT'
   | 'REGR_COUNT'
   | REGR_R2
  | 'REGR_AVGX'
   | 'REGR_AVGY'
   | 'REGR_SXX'
   | 'REGR_SYY'
   | 'REGR_SXY'
    )
   '(' expr1 ',' expr2 ')'
  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

remainder
  : 'REMAINDER'  '(' n2',' n1 ')'
  ;

replace
  : 'REPLACE'  '(' char',' search_string
   ( ',' replacement_string )?
    ')'
  ;

round_datetime
  : 'ROUND'  '(' date ( ',' fmt )? ')'
  ;

round_interval
  : 'ROUND'  '('  interval ( ',' fmt )?  ')'
  ;

round_number
  : 'ROUND'  '(' n ( ',' integer )? ')'
  ;

round_ties_to_even
  : 'ROUND_TIES_TO_EVEN'   '('  n ( ',' integer )?  ')'
  ;

row_number
  : 'ROW_NUMBER'  '('   ')'
   'OVER'   '('  (  window_name |  window_name?  query_partition_clause  ) ')'
  ;

rowidtochar
  : 'ROWIDTOCHAR'  '(' rowid ')'
  ;

rowidtonchar
  : 'ROWIDTONCHAR'  '(' rowid ')'
  ;

rpad
  : 'RPAD'  '(' expr1 ',' n ( ',' expr2 )? ')'
  ;

rtrim
  : 'RTRIM'  '(' char ( ',' set )? ')'
  ;

scn_to_timestamp
  : 'SCN_TO_TIMESTAMP'  '(' number ')'
  ;

sessiontimezone
  : 'SESSIONTIMEZONE'
   ;

set
  : 'SET'   '(' nested_table ')'
  ;

sign
  : 'SIGN'  '(' n ')'
  ;

sin
  : 'SIN'  '(' n ')'
  ;

sinh
  : 'SINH'  '(' n ')'
  ;

skewness_pop
  : 'SKEWNESS_POP'  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE'  )?  '('  expr  ')'
  ;

skewness_samp
  : 'SKEWNESS_SAMP'  ( 'DISTINCT'  | 'ALL'  | 'UNIQUE') ?  '('  expr  ')'
  ;

soundex
  : 'SOUNDEX'  '(' char ')'
  ;

sqrt
  : 'SQRT'  '(' n ')'
  ;

standard_hash
  : 'STANDARD_HASH'  '(' expr ( ',' 'method' )? ')'
  ;

stats_binomial_test
  : 'STATS_BINOMIAL_TEST'  '(' expr1',' expr2',' p
   ( ','  (  'TWO_SIDED_PROB'
    | 'EXACT_PROB'
    | 'ONE_SIDED_PROB_OR_MORE'
    | 'ONE_SIDED_PROB_OR_LESS'
     )
   )?
    ')'
  ;

stats_crosstab
  : 'STATS_CROSSTAB'  '(' expr1',' expr2
   ( ','  (  'CHISQ_OBS'
    | 'CHISQ_SIG'
    | 'CHISQ_DF'
    | 'PHI_COEFFICIENT'
    | 'CRAMERS_V'
    | 'CONT_COEFFICIENT'
    | 'COHENS_K'
     )
   )?
    ')'
  ;

stats_f_test
  : 'STATS_F_TEST'  '(' expr1',' expr2
   ( ','  (   (  'STATISTIC'
    | 'DF_NUM'
    | 'DF_DEN'
    | 'ONE_SIDED_SIG'
     ) ',' expr3
   | 'TWO_SIDED_SIG'
     )
   )?
    ')'
  ;

stats_ks_test
  : 'STATS_KS_TEST'  '(' expr1',' expr2
   ( ','  (  'STATISTIC'  | 'SIG'   ) )?
    ')'
  ;

stats_mode
  : 'STATS_MODE'  '(' expr ')'
  ;

stats_mw_test
  : 'STATS_MW_TEST'  '(' expr1',' expr2
   ( ','  (  'STATISTIC'
    | 'U_STATISTIC'
    | 'ONE_SIDED_SIG'  ',' expr3
   | 'TWO_SIDED_SIG'
     )
   )?
    ')'
  ;

stats_one_way_anova
  : 'STATS_ONE_WAY_ANOVA'  '(' expr1',' expr2
   ( ','  (  'SUM_SQUARES_BETWEEN'
    | 'SUM_SQUARES_WITHIN'
    | 'DF_BETWEEN'
    | 'DF_WITHIN'
    | 'MEAN_SQUARES_BETWEEN'
    | 'MEAN_SQUARES_WITHIN'
    | 'F_RATIO'
    | 'SIG'
     )
   )?
    ')'
  ;

stats_t_test_functions
    : (
   'STATS_T_TEST_ONE'   '('  expr1 ( ',' expr2 )?
  |
    (   (  'STATS_T_TEST_PAIRED'
    | 'STATS_T_TEST_INDEP'
    | 'STATS_T_TEST_INDEPU'
     )  '('  expr1',' expr2
    )
   )
  ( ','  (   (  'STATISTIC'  | 'ONE_SIDED_SIG'   ) ',' expr3 | 'TWO_SIDED_SIG'  | 'DF'   ) )?  ')'
  ;

stats_wsr_test
  : 'STATS_WSR_TEST'  '(' expr1',' expr2
   ( ','  (  'STATISTIC'
    | 'ONE_SIDED_SIG'
    | 'TWO_SIDED_SIG'
     )
   )?
    ')'
  ;

stddev
  : 'STDDEV'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'
   ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

stddev_pop
  : 'STDDEV_POP'  '(' expr ')'
   ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

stddev_samp
  : 'STDDEV_SAMP'  '(' expr ')'
   ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

substr
    : (  'SUBSTR'
   | 'SUBSTRB'
   | 'SUBSTRC'
   | SUBSTR2
  | SUBSTR4
   )
   '(' char',' position ( ',' substring_length )? ')'
  ;

sum
  : 'SUM'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'
   ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

sys_connect_by_path
  : 'SYS_CONNECT_BY_PATH'  '(' column',' char ')'
  ;

sys_context
  : 'SYS_CONTEXT'  '(' 'namespace'',' 'parameter' ( ',' length )? ')'
  ;

sys_dburigen
  : 'SYS_DBURIGEN'  '('  (  column | attribute  )
    rowid?
   ( ','  (  column | attribute  )
    rowid?
   )*
   ( ',' 'text  '('   ')' ' )?
    ')'
  ;

sys_extract_utc
  : 'SYS_EXTRACT_UTC'  '(' datetime_with_timezone ')'
  ;

sys_guid
  : 'SYS_GUID'  '('   ')'
  ;

sys_op_zone_id
  : 'SYS_OP_ZONE_ID'  '('  ( ( schema '.' )? table '.' | t_alias. )? rowid ( ',' scale )?  ')'
  ;

sys_typeid
  : 'SYS_TYPEID'  '(' object_type_value ')'
  ;

sys_xmlagg
  : 'SYS_XMLAGG'  '(' expr ( ',' fmt )? ')'
  ;

sys_xmlgen
  : 'SYS_XMLGEN'  '(' expr ( ',' fmt )? ')'
  ;

sysdate
  : 'SYSDATE'
   ;

systimestamp
  : 'SYSTIMESTAMP'
   ;

tan
  : 'TAN'  '(' n ')'
  ;

tanh
  : 'TANH'  '(' n ')'
  ;

timestamp_to_scn
  : 'TIMESTAMP_TO_SCN'  '(' timestamp ')'
  ;

time_bucket_datetime
  : 'TIME_BUCKET'   '('  datetime ',' stride',' origin',' ( 'START'  | 'END'  )?  timebucket_optional_clause?  ')'
  ;

to_approx_count_distinct
  : 'TO_APPROX_COUNT_DISTINCT'  '(' detail ')'
  ;

to_approx_percentile
  : 'TO_APPROX_PERCENTILE'  '(' detail',' expr',' 'datatype'
   ( ','  (  'DESC' | 'ASC' | 'ERROR_RATE' | 'CONFIDENCE'  ) )? ')'
  ;

to_binary_double
  : 'TO_BINARY_DOUBLE'  '(' expr ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_binary_float
  : 'TO_BINARY_FLOAT'  '(' expr ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_blob_bfile
  : 'TO_BLOB'  '('  bfile ( ',' mime_type)?  ')'
  ;

to_blob_raw
  : 'TO_BLOB'  '('  raw_value  ')'
  ;

to_boolean
  : 'TO_BOOLEAN'  '('  expr  ')'
  ;

to_char_bfile_blob
  : 'TO_CHAR'  '('   (  bfile | blob  ) ( ',' csid)?  ')'
  ;

to_char_character
  : 'TO_CHAR'  '(' nchar | clob | nclob ')'
  ;

to_char_datetime
  : 'TO_CHAR'  '('  (  datetime | interval  ) ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_char_number
  : 'TO_CHAR'  '(' n ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_clob_bfile_blob
  : 'TO_CLOB'  '('   (  bfile | blob  ) ( ',' csid)? ( ',' mime_type)?  ')'
  ;

to_clob_character
  : 'TO_CLOB'  '(' lob_column | char ')'
  ;

to_date
  : 'TO_DATE'  '(' char ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_dsinterval
  : 'TO_DSINTERVAL'   '('  '  (  sql_format | ds_iso_format  ) '
   ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?  ')'
  ;

to_lob
  : 'TO_LOB'  '(' long_column ')'
  ;

to_multi_byte
  : 'TO_MULTI_BYTE'  '(' char ')'
  ;

to_nchar_character
  : 'TO_NCHAR'  '('  ( char | clob | nclob ) ')'
  ;

to_nchar_datetime
  : 'TO_NCHAR'  '('  (  datetime | interval  )
   ( ',' fmt ( ',' 'nlsparam' )? )?
    ')'
  ;

to_nchar_number
  : 'TO_NCHAR'  '(' n ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_nclob
  : 'TO_NCLOB'  '(' lob_column | char ')'
  ;

to_number
  : 'TO_NUMBER'  '(' expr ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_single_byte
  : 'TO_SINGLE_BYTE'  '(' char ')'
  ;

to_timestamp
  : 'TO_TIMESTAMP'  '(' char ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_timestamp_tz
  : 'TO_TIMESTAMP_TZ'  '(' char ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

to_utc_timestamp_tz
  : 'TO_UTC_TIMESTAMP_TZ'   '('  varchar  ')'
  ;

to_vector
  : 'TO_VECTOR'   '('  expr ( ',' number_of_dimensions ( ',' format )? )?  ')'
  ;

to_yminterval
  : 'TO_YMINTERVAL'
     '('  '  (  ( '+' | '-')? years - months
   | ym_iso_format
    ) '
   ( 'DEFAULT'  return_value 'ON'  'CONVERSION'  'ERROR'  )?
    ')'
  ;

translate
  : 'TRANSLATE'  '(' expr ',' from_string ',' to_string ')'
  ;

translate_using
  : 'TRANSLATE'   '('  char 'USING'
     (  'CHAR_CS'  | 'NCHAR_CS'   )
    ')'
  ;

treat
  : 'TREAT'  '(' expr 'AS'   '('  'REF'?   ( schema '.' )? type ')'  | 'JSON'   ')'
  ;

trim
  : 'TRIM'  '(' (  (   (  'LEADING'  | 'TRAILING'  | 'BOTH'   )
    trim_character?
   | trim_character
    )
   'FROM'
    )?
   trim_source
    ')'
  ;

trunc_datetime
  : 'TRUNC'   '('  date ( ',' fmt )?  ')'
  ;

trunc_interval
  : 'TRUNC'   '('  interval ( ',' fmt )?  ')'
  ;

trunc_number
  : 'TRUNC'  '(' n1 ( ',' n2 )?  ')'
  ;

tz_offset
  : 'TZ_OFFSET'  '('  (  'time_zone_name'
   | ' (  '+' | '-'  ) hh ':' mi'
   | 'SESSIONTIMEZONE'
    | 'DBTIMEZONE'
     )
    ')'
  ;

uid
  : 'UID'
   ;

unistr
  : 'UNISTR'  '('  string  ')'
  ;

upper
  : 'UPPER'  '(' char ')'
  ;

user
  : 'USER'
   ;

user_defined_function
  : ( schema '.' )?
   (  ( package '.' )? function | user_defined_operator  )
  (  '@'  dblink '.' )?
  (  '('  ( ( 'DISTINCT'  | 'ALL'  )? expr ( ',' expr )* )?  ')'  )?
  ;

userenv
  : 'USERENV'  '(' 'parameter' ')'
  ;

uuid
  : 'UUID'  '('  ')'
  ;

uuid_to_raw
  : 'UUID_TO_RAW'  '('  uuid_string  ')'
  ;

validate_conversion
  : 'VALIDATE_CONVERSION'  '(' expr 'AS'  type_name
   ( ',' fmt ( ',' 'nlsparam' )? )? ')'
  ;

value
  : 'VALUE'  '(' correlation_variable ')'
  ;

var_pop
  : 'VAR_POP'  '(' expr ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

var_samp
  : 'VAR_SAMP'  '(' expr ')'  ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

variance
  : 'VARIANCE'  '(' ( 'DISTINCT'  | 'ALL'  )? expr ')'
   ( 'OVER'   (  window_name |  '(' analytic_clause ')'   ) )?
  ;

vector
  : 'VECTOR'   '('  expr ( ',' number_of_dimensions ( ',' format )? )?  ')'
  ;

vector_chunks
  : 'VECTOR_CHUNKS'   '('  chunks_table_arguments  ')'
  ;

vector_distance
  : 'VECTOR_DISTANCE'   '('  expr1 ',' expr2 ( ',' metric )?  ')'
  ;

vector_dims
  : 'VECTOR_DIMS'   '('  expr  ')'
  ;

vector_dimension_count
  : 'VECTOR_DIMENSION_COUNT'   '('  expr  ')'
  ;

vector_dimension_format
  : 'VECTOR_DIMENSION_FORMAT'   '('  expr  ')'
  ;

vector_embedding
  : 'VECTOR_EMBEDDING'   '('  ( schema '.')? model_name 'USING'  mining_attribute_clause  ')'
  ;

vector_norm
  : 'VECTOR_NORM'   '('  expr  ')'
  ;

vector_serialize
  : 'VECTOR_SERIALIZE'   '('  expr ( 'RETURNING'   '('  'CLOB'  | VARCHAR2 (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  )?  ')'  )?  ')'
  ;

vsize
  : 'VSIZE'  '(' expr ')'
  ;

width_bucket
  : 'WIDTH_BUCKET'
     '(' expr',' min_value',' max_value',' num_buckets ')'
  ;

xmlagg
  : 'XMLAGG'  '(' XMLType_instance  order_by_clause?  ')'
  ;

xmlcast
  : 'XMLCAST'   '('  value_expression 'AS'  datatype  ')'
  ;

xmlcdata
  : 'XMLCDATA'   '('  value_expr  ')'
  ;

xmlcolattval
  : 'XMLCOLATTVAL'
     '(' value_expr ( 'AS'   (  c_alias | 'EVALNAME'  value_expr  ) )?
   ( ',' value_expr ( 'AS'   (  c_alias | 'EVALNAME'  value_expr  ) )?
   )*
    ')'
  ;

xmlcomment
  : 'XMLCOMMENT'   '('  value_expr  ')'
  ;

xmlconcat
  : 'XMLCONCAT'  '(' XMLType_instance ( ',' XMLType_instance )* ')'
  ;

xmldiff
  : 'XMLDIFF'   '('  XMLType_document',' XMLType_document ( ',' integer',' string )?  ')'
  ;

xmlelement
  : 'XMLELEMENT'   '('  ( 'ENTITYESCAPING'  | 'NOENTITYESCAPING'  )?
    (   '('   'NAME'?   identifier  ')'  |  '('  'EVALNAME'  value_expr  ')'   )
   ( ',' XML_attributes_clause )?
   ( ',' value_expr (  'AS'?   c_alias )? )*
    ')'
  ;

xmlexists
  : 'XMLEXISTS'   '('  XQuery_string  XML_passing_clause?   ')'
  ;

xmlforest
  : 'XMLFOREST'
     '('  value_expr ( 'AS'   (  c_alias | 'EVALNAME'  value_expr  ) )?
   ( ',' value_expr ( 'AS'   (  c_alias | 'EVALNAME'  value_expr  ) )?
   )*
    ')'
  ;

xmlisvalid
  : 'XMLISVALID'   '('  XMLType_instance ( ',' XMLSchema_'URL'  ( ',' element )? )?  ')'
  ;

xmlparse
  : 'XMLPARSE'
     '('  (  'DOCUMENT'  | 'CONTENT'   ) value_expr  'WELLFORMED'? 
    ')'
  ;

xmlpatch
  : 'XMLPATCH'   '('  XMLType_document',' XMLType_document  ')'
  ;

xmlpi
  : 'XMLPI'
     '('   (   '('   'NAME'?   identifier  ')'  |  '('  'EVALNAME'  value_expr  ')'   )
   ( ',' value_expr )?
    ')'
  ;

xmlquery
  : 'XMLQUERY'
     '('  XQuery_string
    XML_passing_clause?
   'RETURNING'  'CONTENT'  ( 'NULL'  'ON'  'EMPTY') ?
    ')'
  ;

xmlsequence
  : 'XMLSEQUENCE'  '('  XMLType_instance
   | sys_refcursor_instance ( ',' fmt )?
    ')'
  ;

xmlserialize
  : 'XMLSERIALIZE'
     '('   (  'DOCUMENT'  | 'CONTENT'   ) value_expr ( 'AS'  datatype )?
   ( 'ENCODING'  xml_encoding_spec )?
   ( 'VERSION'  string_literal )?
   ( 'NO'  'INDENT'  |  (  'INDENT'  ( 'SIZE'  '=' number)?  ) )?
   (  (  'HIDE'  | 'SHOW'   ) 'DEFAULTS'  )?
    ')'
  ;

xmltable
  : 'XMLTABLE'
     '('
   ( XMLnamespaces_clause ',' )? XQuery_string XMLTABLE_options
    ')'
  ;

xmltransform
  : 'XMLTRANSFORM'  '(' XMLType_instance','  (  XMLType_instance
   | string
    )
    ')'
  ;


between_condition
  : expr1  'NOT'?   'BETWEEN'  expr2 'AND'  expr3
  ;

compound_conditions
    : (   '(' condition ')'
  | 'NOT'  condition
  | condition  (  'AND'  | 'OR'   ) condition
   )
  ;

equals_path_condition
  : 'EQUALS_PATH'
     '(' column',' path_string ( ',' correlation_integer )? ')'
  ;

exists_condition
  : 'EXISTS'   '(' subquery ')'
  ;

floating_point_conditions
  : expr 'IS'   'NOT'?    (  'NAN'  | 'INFINITE'   )
  ;

group_comparison_conditions
    : (  expr
    (  '=' |  '=' |  '=' | <> | > | < |  '=' |  '='  )
    (  'ANY'  | 'SOME'  | 'ALL'   )
    '('  (  expression_list | subquery  ) ')'
  |  '('  expr ( ',' expr )*  ')'
    (  '=' |  '=' |  '=' | <>  )
    (  'ANY'  | 'SOME'  | 'ALL'   )
    '('  (  expression_list
   ( ',' expression_list )*
   | subquery
    )
    ')'
  |  '('   '(' expr( ',' expr )* ')'  values_clause  ')'
   )
  ;

in_condition
    : (  expr  'NOT'?   'IN'   '('  (  expression_list | subquery  ) ')'
  |  '('  expr ( ',' expr )*  ')'
    'NOT'?   'IN'   '('  (  expression_list ( ',' expression_list )*
   | subquery
    )
    ')'
   )
  ;

is_a_set_condition
  : nested_table 'IS'   'NOT'?   'A'  'SET'
   ;

is_any_condition
  : ( dimension_column 'IS'  )? 'ANY'
   ;

is_empty_condition
  : nested_table 'IS'   'NOT'?   'EMPTY'
   ;

is_json_condition
  : expr 'IS'   'NOT'?    JSON_modifier_list?  'JSON'  IS_JSON_args
   ( 'FORMAT'  'JSON'  )? (  '('   ( 'STRICT'  | 'LAX'  )  ')'  )? (  (  'WITH'  | 'WITHOUT'  ) 'UNIQUE'  'KEYS'  )?
   | 'VALIDATE'  ( 'CAST') ? ( 'USING') ? schema
  ;

is_of_type_condition
  : expr 'IS'   'NOT'?   'OF'   'TYPE'? 
    '('  'ONLY'?   ( schema '.' )? type
   ( ','  'ONLY'?   ( schema '.' )? type )*
    ')'
  ;

is_present_condition
  : cell_reference 'IS'  'PRESENT'
   ;

json_equal_condition
  : 'JSON_EQUAL'   '('   '(' expr ')' ','  '(' expr ')'   ')'
  ;

json_exists_condition
  : 'JSON_EXISTS'  '('  expr ( 'FORMAT'  'JSON'  )? ',' JSON_basic_path_expression
   ( JSON_passing_clause)?
    JSON_exists_on_error_clause?  ( 'TYPE'   '('   (  'STRICT'  | 'LAX'   )  ')'  )?
    JSON_exists_on_empty_clause?   ')'
  ;

json_textcontains_condition
  : 'JSON_TEXTCONTAINS'  '('  column',' JSON_basic_path_expression',' string  ')'
  ;

like_condition
  : char1  'NOT'?    (  'LIKE'  | 'LIKEC'  | LIKE2 | LIKE4  )
   char2 ( 'ESCAPE'  esc_char )?
  ;

logical_conditions
    : (  'NOT'  | 'AND'  | 'OR'   )
  ;

member_condition
  : expr  'NOT'?   'MEMBER'   'OF'?   nested_table
  ;

null_conditions
  : expr 'IS'   'NOT'?   'NULL'
   ;

regexp_like_condition
  : 'REGEXP_LIKE'  '(' source_char',' pattern
   ( ',' match_param )?
    ')'
  ;

simple_comparison_conditions
    : (  expr
    (  '=' |  '=' |  '=' | <> | > | < |  '=' |  '='  )
   expr
  |  '(' expr ( ',' expr )* ')'
    (  '=' |  '=' |  '=' | <>  )
    '('  expression_list | subquery  ')'
   )
  ;

submultiset_condition
  : nested_table1
   'NOT'?   'SUBMULTISET'   'OF'? 
  nested_table2
  ;

under_path_condition
  : 'UNDER_PATH'   '(' column ( ',' levels )? ',' path_string
   ( ',' correlation_integer )?
    ')'
  ;


calculated_measure_expressions
    : (  av_meas_expression
  | av_simple_expression
  | single_row_function_expression
  | case_expression
  | compound_expression
  | datetime_expression
  | interval_expression
   )
  ;

case_expressions
  : 'CASE'   (  simple_case_expression
   | searched_case_expression
    )
    else_clause?
   'END'
   ;

compound_expressions
    : (   '(' expr ')'
  |  (  '+' | '-' | 'PRIOR'   ) expr
  | expr  (  * | / | '+' | '-' | ||  ) expr
  | expr 'COLLATE'  collation_name
   )
  ;

cursor_expressions
  : 'CURSOR'   '(' subquery ')'
  ;

datetime_expressions
  : expr 'AT'
     (  'LOCAL'
    | 'TIME'  'ZONE'   (  ' ( '+' | '-' )? hh ':' mi
   | 'DBTIMEZONE'
    | 'time_zone_name'
   | expr
    )
    )
  ;

interval_expressions
    : '('  expr1 - expr2  ')'
    (  'DAY'  (  '(' leading_field_precision ')'  )? 'TO'
    'SECOND'  (  '(' fractional_second_precision ')'  )?
   | 'YEAR'  (  '(' leading_field_precision ')'  )? 'TO'
    'MONTH'
     )
  ;

json_object_access_expressions
  : table_alias.JSON_column ( .JSON_object_key array_step* )*
  ;

model_expressions
    : (  measure_column (  (  condition | expr  ) ( ','  (  condition | expr  ) )* )?
  | aggregate_function
    (  (  (  condition | expr  ) ( ','  (  condition | expr  ) )* )?
   | ( single_column_for_loop ( ',' single_column_for_loop )* )?
   |  multi_column_for_loop?
    )
  | analytic_function
   )
  ;

object_access_expressions
    : (  table_alias.column.
  | object_table_alias.
  |  '(' expr ')' .
   )
   (  attribute ( .attribute )*
   ( .method  '(' ( argument ( ',' argument )* )? ')'  )?
  | method  '(' ( argument ( ',' argument )* )? ')'
   )
  ;

placeholder_expressions
  : ':' host_variable
   (  'INDICATOR'? 
   ':' indicator_variable
   )?
  ;

scalar_subquery_expressions
  : subquery
  ;

simple_expressions
    : (  ( query_name.
   | ( schema '.')?  (  table '.' | view '.' | materialized view '.'  )
   | t_alias.
   )?  (  column | 'ROWID'   )
  | 'ROWNUM'
   | string
  | number
  | sequence.  (  'CURRVAL'  | 'NEXTVAL'   )
  | 'NULL'
    )
  ;

type_constructor_expressions
    : 'NEW'?   ( schema '.' )? type_name
    '(' ( expr ( ',' expr )* )? ')'
  ;


component_actions
  : 'ACTIONS'  'COMPONENT'  '='     (  'DATAPUMP'  | 'DIRECT_LOAD'  | 'OLS'  | 'XS'   ) component_action ( ',' component_action )*
   |
   'DV'  component_action 'ON'  object_name ( ',' component_action 'ON'  object_name )*
   | 'SQL_FIREWALL'   (  'SQL'  'VIOLATION'  | 'CONTEXT'  'VIOLATION'  | 'ALL'   ) 'ON'  user_name
   ( ','  (  'SQL'  'VIOLATION'  | 'CONTEXT'  'VIOLATION'  | 'ALL'   ) 'ON'  user_name )*
   | 'PROTOCOL'   (  'HTTP'  | 'FTP'  | 'AUTHENTICATION'   )
  ;

composite_directory_based_partitions
  : 'PARTITION'  'BY'  'DIRECTORY'   '('   '(' column_name ')' ( ',' column_name )? ')'
    (  subpartition_by_range
   | subpartition_by_list
   | subpartition_by_hash
    )
    '('   '('  directory_partition_desc  ')' ( ',' directory_partition_desc )?  ')'
  ;

composite_hash_partitions
  : 'PARTITION'  'BY'  'HASH'   '(' column ( ',' column )* ')'
    (  subpartition_by_range
   | subpartition_by_list
   | subpartition_by_hash
    )
    (  individual_hash_partitions
   | hash_partitions_by_quantity
    )
  ;

composite_list_partitions
  : 'PARTITION'  'BY'  'LIST'   '('  column ( ',' column)*  ')'
  ( 'AUTOMATIC'  ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace )*  ')'  )? )?
    (  subpartition_by_range
   | subpartition_by_list
   | subpartition_by_hash
    )
   '('  list_partition_desc ( ',' list_partition_desc)*  ')'
  ;

composite_range_partitions
  : 'PARTITION'  'BY'  'RANGE'   '('  column ( ',' column)*  ')'
   ( 'INTERVAL'   '('  expr  ')'  ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace)*  ')'  )? )?
    (  subpartition_by_range
   | subpartition_by_list
   | subpartition_by_hash
    )
   '('  range_partition_desc ( ',' range_partition_desc)*  ')'
  ( 'DIRECTORY'  'TABLESPACE'  tablespace_name )?
  ;

condition_clause
    : (  tracking_statistics_clause |  '('  'ON'  PLSQL_function_name  ')'   )
  ;

conditional_insert_clause
  : ( 'ALL'  | 'FIRST'  )?
  'WHEN'  condition
  'THEN'  insert_into_clause
  ( insert_values_clause | insert_set_clause )?
   error_logging_clause?
  ( insert_into_clause ( insert_values_clause | insert_set_clause )?
   error_logging_clause?  )*
  ( 'WHEN'  condition
  'THEN'  insert_into_clause
  ( insert_values_clause | insert_set_clause )?
   error_logging_clause?
  ( insert_into_clause ( insert_values_clause | insert_set_clause )?
   error_logging_clause?  )*
  )*
  ( 'ELSE'  insert_into_clause
   insert_values_clause?
   error_logging_clause?
  ( insert_into_clause ( insert_values_clause | insert_set_clause )?
   error_logging_clause?  )*
  )?
  ;

consistent_hash_partitions
  : 'PARTITION'  'BY'  'CONSISTENT'  'HASH'   '(' column ( ',' column )* ')'
   ( 'PARTITIONS'  'AUTO'  )? 'TABLESPACE'  'SET'  tablespace_set
  ;

consistent_hash_with_subpartitions
  : 'PARTITION'  'BY'  'CONSISTENT'  'HASH'   '(' column ( ',' column )* ')'
    (  subpartition_by_range
   | subpartition_by_list
   | subpartition_by_hash
    )
   ( 'PARTITIONS'  'AUTO'  )?
  ;

constraint
    : (  inline_constraint
  | out_of_line_constraint
  | inline_ref_constraint
  | out_of_line_ref_constraint
   )
  ;

constraint_clauses
    : (  'ADD'   (  out_of_line_constraint+
   | out_of_line_REF_constraint
    )
  | 'MODIFY'   (  'CONSTRAINT'  constraint_name
   | 'PRIMARY'  'KEY'
    | 'UNIQUE'   '(' column ( ',' column )* ')'
    ) constraint_state  'CASCADE'?    precheck_state?
  | 'RENAME'  'CONSTRAINT'  old_name 'TO'  new_name
  | ( drop_constraint_clause )+
   )
  ;

constraint_state
  : ( ( 'NOT') ? 'DEFERRABLE'  ( 'INITIALLY'   ( 'IMMEDIATE'  | 'DEFERRED'  ) )? )?
   | 'INITIALLY'   (  'IMMEDIATE'  | 'DEFERRED'   )   'NOT'?    'DEFERRABLE'? 
  )?
  ( 'RELY'  | 'NORELY'  )?
   using_index_clause?
  ( 'ENABLE'  | 'DISABLE'  )?
  ( 'VALIDATE'  | 'NOVALIDATE'  )?
   exceptions_clause?
  ;

container_data_clause
    : (
  'SET'  'CONTAINER_DATA'  '='  (  'ALL'  | 'DEFAULT'  |  '('  container_name ( ',' container_name )*  ')'   )
  |
  'ADD'  'CONTAINER_DATA'  '='  '('  container_name ( ',' container_name )*  ')'
  |
  'REMOVE'  'CONTAINER_DATA'  '='  '('  container_name ( ',' container_name )*  ')'
   )
  ( 'FOR'  ( schema '.' )? container_data_object )?
  ;

container_map_clause
  : 'CONTAINER_MAP'  'UPDATE'   (  add_table_partition | split_table_partition  )
  ;

containers_clause
  : 'CONTAINERS'  '('  ( schema '.')?  (  table | view  )   ')'
  ;

context_clause
  : ( 'WITH'  'INDEX'  CONTEXT','
   'SCAN'  'CONTEXT'  implementation_type
   ( 'COMPUTE'  'ANCILLARY'  'DATA'  )?
  )?
  ( 'WITH'  'COLUMN'  'CONTEXT'  )?
  ;

controlfile_clauses
  : 'CREATE'   (  ( 'LOGICAL'  | 'PHYSICAL'  )? 'STANDBY'  | 'FAR'  'SYNC'  'INSTANCE'   )
   'CONTROLFILE'  'AS'
    'filename'  'REUSE'? 
  | 'BACKUP'  'CONTROLFILE'  'TO'
     (  'filename'  'REUSE'? 
   | trace_file_clause
    )
  ;

convert_database_clause
  : 'CONVERT'  'TO'   '('  'PHYSICAL'  | 'SNAPSHOT'   ')'  'STANDBY'
   ;

convert_redundancy_clause
  : 'CONVERT'  'TO'  'FLEX'  'REDUNDANCY'
   ;

copy_op
  : 'COPY'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   )  'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   )  'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'   )  'ON'  'EMPTY'  )?
  ;

cost_matrix_clause
  : 'COST'
     (  'MODEL'  ( 'AUTO') ?
   |  '('  class_value ( ',' class_value)*  ')'
   'VALUES'   '('   '('  cost_value ( ',' cost_value)* ')'
   ( ','  '(' cost_value ( ',' cost_value)*  ')'  )*
    ')'
    )
  ;

create_datafile_clause
  : 'CREATE'  'DATAFILE'
     (  'filename' | filenumber  )
   ( ',' 'filename' | filenumber )*
   }
   ( 'AS'   (  file_specification
   ( ',' file_specification )*
   | 'NEW'
     )
   )?
  ;

create_single_column_domain
  : 'CREATE'  'DOMAIN'  ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.')? domain_name 'AS'  datatype
  column_properties_clause?
   | ( 'DISPLAY'  display_expression )?
   | ( 'ORDER'  order_expression )?
   |  annotations_clause?
  ;

create_multi_column_domain
  : 'CREATE'  'DOMAIN'  ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.')? domain_name 'AS'
    '('  domain_column 'AS'  datatype column_properties_clause? ( ',' column_properties_clause)?  ')'
   | ( 'DISPLAY'  display_expression )?
   | ( 'ORDER'  order_expression )?
   |  annotations_clause?
  ;

create_flexible_domain
  : 'CREATE'  'FLEXIBLE'  'DOMAIN'  ( 'IF'  'NOT'  'EXISTS'  )? ( schema '.')? domain_name
    '('  domain_column ( ',' domain_column)*  ')'
   'CHOOSE'  'DOMAIN'  'USING'   '('  domain_discriminant_column  '(' datatype ')' ( ',' datatype)*  ')'
  'FROM'
     (  'DECODE'   '(' expr ',' search_expr ',' result_expr ( ',' search_expr ',' '('  result_expr  ')' ( ',' result_expr)*)*  ')'
   | 'CASE'   (  expr  ( 'WHEN'  comparison_expr 'THEN'  return_expr  )+
   |  (  'WHEN'  condition 'THEN'  return_expr )+  )
   ( 'ELSE'  else_expr )?
   'END'   )
  ;

create_file_dest_clause
  : 'CREATE_FILE_DEST'  '='  (  'NONE'  | 'directory_path_name' | diskgroup_name  )
  ;

create_key
  : 'CREATE'   'ENCRYPTION'?   'KEY'   (  mkid ':' mk | mk  )
   ( 'USING'  'TAG'  'tag' )?
   ( 'USING'  'ALGORITHM'  'encrypt_algorithm' )?
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
   ( 'CONTAINER'  '='  (  'ALL'  | 'CURRENT'   )  )?
  ;

create_keystore
  : 'CREATE'
     (  'KEYSTORE'  'keystore_location'
   |  'LOCAL'?   'AUTO_LOGIN'  'KEYSTORE'  'FROM'  'KEYSTORE'  'keystore_location'
    )
   'IDENTIFIED'  'BY'  keystore_password
  ;

create_mv_refresh
    : (  'REFRESH'
     (   (  'FAST'  | 'COMPLETE'  | 'FORCE'   )
   |  (  'ON'  'DEMAND'
    | 'ON'  'COMMIT'
    | 'ON'  'STATEMENT'
     )
   | 'START'  'WITH'  date
   | 'NEXT'  date
   | 'WITH'   (  'PRIMARY'  'KEY'  | 'ROWID'   )
   | 'USING'
    ( 'DEFAULT'  ( 'MASTER'  | 'LOCAL'  )? 'ROLLBACK'  'SEGMENT'
    | ( 'MASTER'  | 'LOCAL'  )? 'ROLLBACK'  'SEGMENT'  rollback_segment
   )+
   | 'USING'
     (  'ENFORCED'  | 'TRUSTED'   )  'CONSTRAINTS'
     )+
  | 'NEVER'  'REFRESH'
    )
  ;

create_pdb_clone
    : (   (  'FROM'   (  src_pdb_name (  '@'  dblink )?  )  |  (  NON$'CDB'   '@'  dblink  )   )
  |
    (  'AS'  'PROXY'  'FROM'  src_pdb_name '@'  dblink  )
   )
    parallel_pdb_creation_clause?
    default_tablespaces?
    pdb_storage_clause?
    file_name_convert?
    service_name_convert?
    path_prefix_clause?
    tempfile_reuse_clause?
   ( 'SNAPSHOT'  'COPY'  )?
    user_tablespaces_clause?
    standbys_clause?
    logging_clause?
    create_file_dest_clause?
    keystore_clause?
    pdb_refresh_mode_clause?
   ( 'RELOCATE'  ( 'KEEP'  'SOURCE'  )? ( 'AVAILABILITY'   ( 'MAX'  | 'NORMAL'  )  )?
   pdb_refresh_mode_clause )?
   ( 'NO'  'DATA'  )?
   ( 'HOST'  '=' 'hostname' )?
   ( 'PORT'  '=' number )?
  ;

create_pdb_from_mirror_copy
  : new_pdb_name 'FROM'  base_pdb_name  '@' dblinkname
  'USING'  'MIRROR'  'COPY'  mirror_name
  ;

create_pdb_from_seed
  : 'ADMIN'  'USER'  admin_user_name 'IDENTIFIED'  'BY'  password
    pdb_dba_roles?
    parallel_pdb_creation_clause?
    default_tablespace?
    pdb_storage_clause?
    file_name_convert?
    service_name_convert?
    path_prefix_clause?
    tempfile_reuse_clause?
    user_tablespaces_clause?
    standbys_clause?
    logging_clause?
    create_file_dest_clause?
   ( 'HOST'  '=' 'hostname' )?
   ( 'PORT'  '=' number )?
  ;

create_pdb_from_xml
  : ( 'AS'  'CLONE'  )? 'USING'  filename
   ( source_file_name_convert | source_file_directory )?
   (  (  ( 'COPY'  | 'MOVE'  )? file_name_convert  )  | 'NOCOPY'  )?
    service_name_convert?
    default_tablespace?
    pdb_storage_clause?
    path_prefix_clause?
    tempfile_reuse_clause?
    user_tablespaces_clause?
    standbys_clause?
    logging_clause?
    create_file_dest_clause?
   ( 'HOST'  '=' 'hostname' )?
   ( 'PORT'  '=' number )?
  ;

create_zonemap_as_subquery
  : 'CREATE'  'MATERIALIZED'  'ZONEMAP'  ( 'IF'  'NOT'  'EXISTS'  )?
   ( schema '.' )? zonemap_name
    zonemap_attributes?
    zonemap_refresh_clause?
   (  (  'ENABLE'  | 'DISABLE'   )  'PRUNING'  )?
   'AS'  query_block
  ;

create_zonemap_on_table
  : 'CREATE'  'MATERIALIZED'  'ZONEMAP'  ( 'IF'  'NOT'  'EXISTS'  )?
   ( schema '.' )? zonemap_name
    zonemap_attributes?
    zonemap_refresh_clause?
   (  (  'ENABLE'  | 'DISABLE'   )  'PRUNING'  )?
   'ON'  ( schema '.' )?  (  table | materialized_view  )   '('  column ( ',' column)*  ')'
  ;

cross_outer_apply_clause
    : (  'CROSS'  | 'OUTER'   )  'APPLY'   (  table_reference | collection_expression  )
  ;

cube_meas
  : meas_name '('  base_meas_clause | calc_meas_clause  ')'
  ;

cycle_clause
    : ( 'CYCLE'  c_alias ( ',' c_alias)*
   'SET'  cycle_mark_c_alias 'TO'  cycle_value
   'DEFAULT'  no_cycle_value
   )
  ;

database_file_clauses
    : (  'RENAME'  'FILE'  'filename' ( ',' 'filename' )*
   'TO'  'filename'
  | create_datafile_clause
  | alter_datafile_clause
  | alter_tempfile_clause
  | move_datafile_clause
   )
  ;

database_logging_clauses
    : (  'LOGFILE'
    ( 'GROUP'  integer )? file_specification
   ( ',' ( 'GROUP'  integer )? file_specification )*
  | 'MAXLOGFILES'  integer
  | 'MAXLOGMEMBERS'  integer
  | 'MAXLOGHISTORY'  integer
  |  (  'ARCHIVELOG'  | 'NOARCHIVELOG'   )
  | 'FORCE'  'LOGGING'
   | 'SET'  'STANDBY'  'NOLOGGING'  'FOR'   ( 'DATA'  'AVAILABILITY'  | 'LOAD'  'PERFORMANCE'  )
   )
  ;

datafile_tempfile_clauses
    : (  'ADD'   (  'DATAFILE'  | 'TEMPFILE'   )
   ( file_specification ( ',' file_specification )* )?
  | 'DROP'   ( 'DATAFILE'  | 'TEMPFILE'   )   (  'filename' | file_number  )
  | 'SHRINK'  'TEMPFILE'   (  'filename' | file_number  )  ( 'KEEP'  size_clause)?
  | 'RENAME'  'DATAFILE'  'filename' ( ',' 'filename' )*
   'TO'  'filename' ( ',' 'filename' )*
  |  (  'DATAFILE'  | 'TEMPFILE'   )   (  'ONLINE'  | 'OFFLINE'   )
   )
  ;

datafile_tempfile_spec
  : ( 'filename' | 'ASM_filename' )?
  ( 'SIZE'  size_clause )?
   'REUSE'? 
   autoextend_clause?
  ;

datatype_domain
    : '('  datatype ( 'DOMAIN'  ( domain_owner.)? domain_name )?
   |  'DOMAIN'?   ( domain_owner.)? domain_name  ')'
  ;

db_user_proxy_clauses
  : ( 'WITH'
     (  'ROLE'   (  role_name ( ',' role_name)*
   | 'ALL'  'EXCEPT'  role_name ( ',' role_name)*
    )
   | 'NO'  'ROLES'
     )
  )?
  ( 'AUTHENTICATION'  'REQUIRED'  )?
  ;

dblink
  : database( '.' domain ( '.' domain )* )? (  '@'  connection_qualifier )?
  ;

dblink_authentication
  : 'AUTHENTICATED'  'BY'  user 'IDENTIFIED'  'BY'  password
  ;

deallocate_unused_clause
  : 'DEALLOCATE'  'UNUSED'  ( 'KEEP'  size_clause )?
  ;

default_aggregate_clause
  : 'DEFAULT'  'AGGREGATE'  'BY'  aggr_function
  ;

default_clause
  : 'DEFAULT'  ( 'ON'  'NULL'  ( 'FOR'   '('  'INSERT'   (  'ONLY'  | 'AND'  'UPDATE'   )   ')'  )? )? default_expression
  ;

default_cost_clause
  : 'DEFAULT'  'COST'   '(' cpu_cost',' io_cost',' network_cost ')'
  ;

default_index_compression
  : 'INDEX'   (  'COMPRESS'  'ADVANCED'   (  'LOW'  | 'HIGH'   )
   | 'NOCOMPRESS'
     )
  ;

default_measure_clause
  : 'DEFAULT'  'MEASURE'  measure
  ;

default_selectivity_clause
  : 'DEFAULT'  'SELECTIVITY'  default_selectivity
  ;

default_settings_clauses
    : (  'DEFAULT'  'EDITION'  '=' edition_name
  | 'SET'  'DEFAULT'   (  'BIGFILE'  | 'SMALLFILE'   )  'TABLESPACE'
   | 'DEFAULT'  'TABLESPACE'  tablespace
  | 'DEFAULT'   'LOCAL'?   'TEMPORARY'  'TABLESPACE'   (  tablespace | tablespace_group_name  )
  | 'RENAME'  'GLOBAL_NAME'  'TO'  database'.' domain ( '.' domain )*
  | 'ENABLE'  'BLOCK'  'CHANGE'  'TRACKING'  ( 'USING'  'FILE'  'filename'  'REUSE'?   )?
  | 'DISABLE'  'BLOCK'  'CHANGE'  'TRACKING'
   | ( 'NO') ? 'FORCE'  'FULL'  'DATABASE'  'CACHING'
   | 'CONTAINERS'  'DEFAULT'  'TARGET'  '='  (   '(' container_name ')'  | 'NONE'   )
  | flashback_mode_clause
  | undo_mode_clause
  | set_time_zone_clause
   )
  ;

default_table_compression
  : 'TABLE'   (  'COMPRESS'  'FOR'  'OLTP'
    | 'COMPRESS'  'FOR'  'QUERY'   (  'LOW'  | 'HIGH'   )
   | 'COMPRESS'  'FOR'  'ARCHIVE'   (  'LOW'  | 'HIGH'   )
   | 'NOCOMPRESS'
     )
  ;

default_tablespace
  : 'DEFAULT'  'TABLESPACE'  tablespace
  ( 'DATAFILE'  datafile_tempfile_spec )?
   extent_management_clause?
  ;

default_tablespace_params
  : 'DEFAULT'   default_table_compression?   default_index_compression?
    inmemory_clause?   ilm_clause?   storage_clause?
  ;

default_temp_tablespace
  : ( 'BIGFILE'  | 'SMALLFILE'  )? 'DEFAULT'
    (   (  'TEMPORARY'  'TABLESPACE'   )
  |  (  'LOCAL'  'TEMPORARY'  'TABLESPACE'  'FOR'   (  'ALL'  | 'LEAF'   )   )
   ) tablespace
  ( 'TEMPFILE'  file_specification ( ',' file_specification )*)?
   extent_management_clause?
  ;

deferred_segment_creation
  : 'SEGMENT'  'CREATION'   (  'IMMEDIATE'  | 'DEFERRED'   )
  ;

delete_secret
  : 'DELETE'  'SECRET'  'FOR'  'CLIENT'  'client_identifier'
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

delete_secret_seps
  : 'DELETE'  'SECRET'  'secret' 'FOR'  'CLIENT'  'client_identifier'
   'FROM'   'LOCAL'?   'AUTO_LOGIN'  'KEYSTORE'  'directory'
  ;

dependent_tables_clause
  : 'DEPENDENT'  'TABLES'
    '('  table  '('  partition_spec ( ',' partition_spec)*
   ( ',' table  '('  partition_spec ( ',' partition_spec)* )?
    ')'
   ')'
  ;

destination_predicate
  : vertex_reference 'IS'  ( 'NOT') ? 'DESTINATION'  'OF'  edge_reference
  ;

dim_by_clause
  : 'DIMENSION'  'BY'   '('  dim_key ( ',' dim_key )*  ')'
  ;

dim_key
  : dim_ref
   classification_clause*
   'KEY'
     ( ( '(' )? ( alias '.' )? fact_column ( ')' )?
   |
    '('  ( alias '.' )? fact_column ( ',' ( alias '.' )? fact_column)*  ')'
    )
   'REFERENCES'
     ( ( '(' )? attribute ( ')' )?
   |
    '('  attribute ( ',' attribute)*  ')'
    )
   'HIERARCHIES'   '('  hier_ref ( ',' hier_ref)*  ')'
  ;

dim_order_clause
  : attribute ( 'ASC'  | 'DESC'  )? ( 'NULLS'   (  'FIRST'  | 'LAST'   )  )?
  ;

dim_ref
  : ( schema '.' )? attr_dim_name ( ( 'AS') ? dim__alias )?
  ;

dimension_join_clause
    : (  'JOIN'  'KEY'
     (  child_key_column
   |  '(' child_key_column ( ',' child_key_column )* ')'
    )
   'REFERENCES'  parent_level
   )+
  ;

directive
    : '@'  name  arguments?
  ;

directives
  : directive+
  ;

directory_based_partitions
  : 'PARTITION'  'BY'  'DIRECTORY'   '('   '(' column_name ')' ( ',' column_name)* ')'
   '('   '('  'PARTITION'   partition?  table_partition_description  ')' ( ',' 'PARTITION'   partition?
   table_partition_description )?  ')'
   ( 'DIRECTORY'  'TABLESPACE'  tablespace_name )?
  ;

graph_table_column_definition
  : value_expression ( 'AS'  column_name )?
  ;

graph_table_columns_clause
  : 'COLUMNS'   '('   '('  graph_table_column_definition  ')' ( ',' graph_table_column_definition )*  ')'
  ;

graph_table
  : 'GRAPH_TABLE'   '('  graph_reference graph_pattern graph_table_shape  ')'
  ;

graph_table_label_and_properties
    : graph_table_label_properties_clause?
   (  '('  graph_table_label_clause  ')'  )*
  ;

graph_table_label_clause
    : '('  '('   '('  'LABEL'  label_identifier  ')'  |  '(' 'DEFAULT'  'LABEL'  ')'   ')'  ')'   graph_table_label_properties_clause?
  ;

graph_table_label_properties_clause
    : '('  'NO'  'PROPERTIE'  ')'  |  '('  'PROPERTIES'  graph_table_properties_alternatives  ')'   ')'
  ;

graph_table_properties_alternatives
    : 'ARE'?   'ALL'  'COLUMNS'  ( 'EXCEPT'   '('  column_name_list  ')'  )?
   |  '('  column_or_expression+  ')'
  ;

graph_table_rows_clause
    : (  'ONE'  'ROW'  'PER'  'MATCH'  | one_row_per_iteration  )
  ;

graph_table_shape
    : graph_table_rows_clause?  graph_table_columns_clause
  ;

group_by_clause
    : ( 'HAVING'  condition )?
   'GROUP'  'BY'
     '('   '('   '('
   expr | c_alias | position
   | rollup_cube_clause
   | grouping_sets_clause ')'
   ( ','  '('  expr | c_alias | position
   | rollup_cube_clause
   | grouping_sets_clause ')'  )*
    ')'
   | 'ALL'
     ')'
   ( 'HAVING'  condition )?
  ;

grouping_expression_list
  : expression_list ( ',' expression_list )*
  ;

grouping_sets_clause
  : 'GROUPING'  'SETS'
    '('  (  rollup_cube_clause | grouping_expression_list  )  ')'
  ;

hash_partitions
  : 'PARTITION'  'BY'  'HASH'   '(' column ( ',' column )* ')'
   (  individual_hash_partitions
  | hash_partitions_by_quantity
   )
  ;

hash_partitions_by_quantity
  : 'PARTITIONS'  hash_partition_quantity
  ( 'STORE'  'IN'   '(' tablespace ( ',' tablespace )* ')'  )?
  ( table_compression | index_compression )?
  ( 'OVERFLOW'  'STORE'  'IN'   '(' tablespace ( ',' tablespace )* ')'  )?
  ;

hash_subparts_by_quantity
  : 'SUBPARTITIONS'  integer ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace)*  ')' )?
  ;

heap_org_table_clause
    : table_compression?   inmemory_table_clause?   ilm_clause?
  ;

hier_ancestor_expression
  : 'HIER_ANCESTOR'   '('  member_expression 'AT'
     (  'LEVEL'  level_ref
   | 'DEPTH'  depth_expression
    )
    ')'
  ;

hier_ancestors
  : 'HIER_ANCESTORS'   '('  member_expr  self_clause?   ')'
  ;

hier_descendants
  : 'HIER_DESCENDANTS'   '('  member_expr  self_clause?
   ( 'AT'   (  'LEVEL'  level_name | 'DEPTH'  level_depth | 'LEAF'   )  )? ')'
  ;

hier_attr_clause
  : hier_attr_name classification_clause*
  ;

hier_attr_name
    : (  'MEMBER_NAME'
    | 'MEMBER_UNIQUE_NAME'
    | 'MEMBER_CAPTION'
    | 'MEMBER_DESCRIPTION'
    | 'LEVEL_NAME'
    | 'HIER_ORDER'
    | 'DEPTH'
    | 'IS_LEAF'
    | 'PARENT_LEVEL_NAME'
    | 'PARENT_UNIQUE_NAME'
    )
  ;

hier_attrs_clause
  : 'HIERARCHICAL'  'ATTRIBUTES'   '('  hier_attr_clause ( ',' hier_attr_clause )*  ')'
  ;

hier_children
  : 'HIER_CHILDREN'   '('  member_expr  ')'
  ;

hier_condition
  : 'HIER_CONDITION'   '('  member_expr 'IS'   'NOT'? 
   ( 'IN'  member_set |
    (  'PARENT'  | 'CHILD'  | 'ROOT'  'ANCESTOR'  | ( 'LEAF') ? 'DESCENDANT'
    | 'SIBLING'  | 'ANCESTOR'  'AT'  'LEVEL'  level  )
   ( 'OR'  'SELF') ? 'OF'  )? 'WITHIN'  'HIERARCHY'  hierarchy_ref
   (  (  'INCLUDE'  | 'SKIP'   )  'WHEN'  'NULL') ?
    ')'
  ;

hier_count
  : 'HIER_COUNT'   '('  ( 'DISTINCT') ? member_set
   'WITHIN'  'HIERARCHY'  hierarchy_ref
   (  (  'INCLUDE'  | 'SKIP'   )  'WHEN'  'NULL'  )?  ')'
  ;

hier_distinct
  : 'HIER_DISTINCT'   '('  member_set  ')'
  ;

hier_expand
  : 'HIER_EXPAND'   '('  member_set 'BY'  member_to_set_func  ')'
  ;

hier_first_expression
    : 'HIER_FIRST'   '('  member_set  ')'
  ;

hier_id
    : 'MEASURES'  |  '('   '('  dim_alias. ')'  hier_alias  ')'
  ;

hier_ids
    : hier_id hier_id*
  ;

hier_last_expression
    : 'HIER_LAST'   '('  member_set  ')'
  ;

hier_intersect
  : 'HIER_INTERSECT'   '('  member_set ',' member_set  ')'
  ;

hier_lead_lag_clause
  : member_expression 'OFFSET'  offset_expr
   ( 'WITHIN'
     (   (  'LEVEL'  | 'PARENT'   )
   | 'ACROSS'  'ANCESTOR'  'AT'  'LEVEL'  level_ref ( 'POSITION'  'FROM'   (  'BEGINNING'  | 'END'   )  )?
    )
   )?
  ;

hier_lead_lag_expression
    : (  'HIER_LEAD'  | 'HIER_LAG'   )   '('  hier_lead_lag_clause  ')'
  ;

hier_level_members
  : 'HIER_LEVEL_MEMBERS'
     '('  member_expr ( 'WITHIN'   (  'LEVEL'  | 'PARENT'  | 'ANCESTOR'  'AT'
     (  'LEVEL'  level_name | 'DEPTH'  level_depth  )
    )
   )?
    ')'
  ;

hier_member_at_expression
    : 'HIER_MEMBER_AT'   '('  member_set ',' number  ')'
  ;

hier_member_set
  : 'HIER_MEMBER_SET'   '('  member_expr ( ',' member_expr )*  ')'
  ;

hier_minus
  : 'HIER_UNION'   '('  member_set ',' member_set  ')'
  ;

hier_navigation_expression
    : (
   hier_ancestor_expression
   | hier_parent_expression
   | hier_lead_lag_expression
   | hier_first_expression
   | hier_last_expression
   | hier_member_at_expression
   )
  ;

hier_parent_expression
  : 'HIER_PARENT'   '('  member_expression  ')'
  ;

hier_siblings
  : 'HIER_SIBLINGSS'   '('  member_expr  self_clause?   ')'
  ;

hier_position
  : 'HIER_POSITION'   '('  member_expr 'IN'  member_set
   'WITHIN'  'HIERARCHY'  hierarchy_ref
   (  (  'INCLUDE'  | 'SKIP'   )  'WHEN'  'NULL'  )?  ')'
  ;

hier_range
  : 'HIER_RANGE'   '('  member_set
    (  'FIRST'  number | 'LAST'  number | 'BETWEEN'  number 'AND'  number  )
    'PERCENT'? 
    ')'
  ;

hier_ref
  : ( schema '.' )? hier_name (  'AS'?   hier_alias )?  'DEFAULT'? 
  ;

hier_union
  : 'HIER_UNION'   '('  member_set ',' member_set  ')'
  ;

hier_union_all
  : 'HIER_UNION_ALL'   '('  member_set ',' member_set  ')'
  ;

hier_using_clause
  : 'USING'  ( schema '.' )? attribute_dimension level_hier_clause
  ;

hier_window
  : 'HIER_WINDOW'   '('  member_set 'RELATIVE'  'TO'  member_expr
   'BETWEEN'   (  preceding_boundary | following_boundary  )   ')'
  ;

hierarchical_query_clause
    : (  'CONNECT'  'BY'   'NOCYCLE'?   condition ( 'START'  'WITH'  condition )?
  | 'START'  'WITH'  condition 'CONNECT'  'BY'   'NOCYCLE'?   condition
   )
  ;

hierarchy_clause
  : 'HIERARCHY'  hierarchy
   '(' child_level ( 'CHILD'  'OF'  parent_level )+
    dimension_join_clause?
   ')'
  ;

hierarchy_ref
  : ( attr_dim_alias. )? hier_alias
  ;

identity_clause
    : 'GENERATED'  ( 'ALWAYS'  | 'BY'  'DEFAULT'  ( 'ON'  'NULL'  ( 'FOR'   '('  'INSERT'   (  'ONLY'  | 'AND'  'UPDATE'   )  ')' )? )? )?
   'AS'  'IDENTITY'  (  '('  identity_options  ')'  )?
  ;

identity_options
    : (  'START'  'WITH'   '('  integer | 'LIMIT'  'VALUE'   ')'
  | 'INCREMENT'  'BY'  integer
  |  '('  'MAXVALUE'  integer | 'NOMAXVALUE'   ')'
  |  '('  'MINVALUE'  integer | 'NOMINVALUE'   ')'
  |  '('  'CYCLE'  | 'NOCYCLE'   ')'
  |  '('  'CACHE'  integer | 'NOCACHE'   ')'
  |  '('  'SCALE'   (  'EXTEND'  | 'NOEXTEND'   )   ')'
  |  '('  'ORDER'  | 'NOORDER'   ')'   )+
  ;

ilm_clause
  : 'ILM'
    (  'ADD'  'POLICY'  ilm_policy_clause
  |  (  'DELETE'  | 'ENABLE'  | 'DISABLE'   )  'POLICY'  ilm_policy_name
  | 'DELETE_ALL'  | 'ENABLE_ALL'  | 'DISABLE_ALL'
    )
  ;

ilm_compression_policy
    : (  table_compression  (  'SEGMENT'  | 'GROUP'   )
    (   (  'AFTER'  ilm_time_period 'OF'   (   (  'NO'  'ACCESS'   )  |  (  'NO'  'MODIFICATION'   )  | 'CREATION'   )  )
  |  (  'ON'  function_name  )   )
   )
  |
   (   (  'ROW'  'STORE'  'COMPRESS'  'ADVANCED'
    | 'COLUMN'  'STORE'  'COMPRESS'  'FOR'  'QUERY'
     )
   'ROW'  'AFTER'  ilm_time_period 'OF'  'NO'  'MODIFICATION'
    )
  ;

ilm_inmemory_policy
    : (  'SET'  'INMEMORY'   inmemory_attributes?
  | 'MODIFY'  'INMEMORY'  inmemory_memcompress
  | 'NO'  'INMEMORY'
    )
   'SEGMENT'? 
   (  'AFTER'  ilm_time_period 'OF'   (  'NO'  'ACCESS'  | 'NO'  'MODIFICATION'  | 'CREATION'   )
   | 'ON'  function_name
    )
  ;

ilm_policy_clause
    : (  ilm_compression_policy | ilm_tiering_policy | ilm_inmemory_policy  )
  ;

ilm_tiering_policy
    : (  'TIER'  'TO'  tablespace ( 'SEGMENT'  | 'GROUP'  )? ( 'ON'  function_name )?  )
  |
   (  'TIER'  'TO'  tablespace 'READ'  'ONLY'  ( 'SEGMENT'  | 'GROUP'  )?
    (   (  'AFTER'  ilm_time_period 'OF'   (   (  'NO'  'ACCESS'   )  |  (  'NO'  'MODIFICATION'   )  | 'CREATION'   )  )
   |  (  'ON'  function_name  )   )  )
  ;

ilm_time_period
  : integer  (   (  'DAY'  | 'DAYS'   )  |  (  'MONTH'  | 'MONTHS'   )  |  (  'YEAR'  | 'YEARS'   )   )
  ;

implementation_clause
    : (  'ANCILLARY'  'TO'  primary_operator
    '('  parameter_type ( ',' parameter_type )* ')'
   ( ',' primary_operator
    '('  parameter_type ( ',' parameter_type )* ')'
   )*
  | context_clause
   )
  ;

immutable_table_clauses
  : immutable_table_no_drop_clause immutable_table_no_delete_clause
  ;

immutable_table_no_delete_clause
  : 'NO'  'DELETE'   '('   'LOCKED'?   |  '('  'UNTIL'  integer 'DAYS'  'AFTER'  'INSERT'  ( 'LOCKED') ?  ')'   ')'
  ;

immutable_table_no_drop_clause
  : 'NO'  'DROP'   '('   'LOCKED'?   |  '('  'UNTIL'  integer 'DAYS'  'AFTER'  'INSERT'  ( 'LOCKED') ?  ')'   ')'
  ;

import_keys
  : 'IMPORT'   'ENCRYPTION'?   'KEYS'  'WITH'  'SECRET'  secret
   'FROM'  'filename'
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'  keystore_password
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

incomplete_file_name
  : +diskgroup_name (  '(' template_name ')'  )?
  ;

index_attributes
  : (  (  physical_attributes_clause
   | logging_clause
   | 'ONLINE'
    | 'TABLESPACE'   (  tablespace | 'DEFAULT'   )
   | index_compression
   |  (  'SORT'  | 'NOSORT'   )
   | 'REVERSE'
    | 'VISIBLE'  | 'INVISIBLE'
    | partial_index_clause
   | parallel_clause
   | annotations_clause
    )+
  )?
  ;

index_compression
    : (  prefix_compression
  | advanced_index_compression
   )
  ;

index_expr
    : (  column | column_expression  )
  ;

index_ilm_clause
  : 'ILM'
     '('
   ( 'ADD'  'POLICY'  |  '('  'DELETE'  'POLICY'  policy_name  ')'  )?
   policy_clause
    ')'
  ;

index_org_overflow_clause
    : ( 'INCLUDING'  column_name )?
  'OVERFLOW'   segment_attributes_clause?
  ;

index_org_table_clause
  : (  (  mapping_table_clause
   | 'PCTTHRESHOLD'  integer
   | prefix_compression
    )+
  )?
   index_org_overflow_clause?
  ;

index_partition_description
  : 'PARTITION'
   ( partition
   (  (  segment_attributes_clause
   | index_compression
    )+
   | 'PARAMETERS'   '('  'ODCI_parameters'  ')'
   )?
   ( 'USABLE'  | 'UNUSABLE'  )?
  )?
  ;

index_partitioning_clause
  : 'PARTITION'   partition?
   'VALUES'  'LESS'  'THAN'   '(' literal( ',' literal)*  ')'
    segment_attributes_clause?
  ;

index_properties
  : (  (   (  global_partitioned_index
   | local_partitioned_index
    )
   | index_attributes
    )+
  | 'INDEXTYPE'  'IS'   (  domain_index_clause
   | XMLIndex_clause
    )
  )?
  ;

index_subpartition_clause
    : (  'STORE'  'IN'   '(' tablespace( ',' tablespace )* ')'
  |  '(' 'SUBPARTITION'
     subpartition? ( 'TABLESPACE'  tablespace )?  index_compression?  ( 'USABLE'  | 'UNUSABLE'  )?
   ( ',' 'SUBPARTITION'
     subpartition? ( 'TABLESPACE'  tablespace )?  index_compression?  ( 'USABLE'  | 'UNUSABLE'  )?
   )*
    ')'
   )
  ;

indexing_clause
  : 'INDEXING'   (  'ON'  | 'OFF'   )
  ;

individual_hash_partitions
    : '('  'PARTITION'  partition? read_only_clause? indexing_clause? partitioning_storage_clause?
   ( ',' 'PARTITION'  partition? read_only_clause? indexing_clause? partitioning_storage_clause? )*  ')'
  ;

individual_hash_subparts
  : 'SUBPARTITION'  subpartition? read_only_clause? indexing_clause? partitioning_storage_clause?
  ;

inline_constraint
  : ( 'CONSTRAINT'  constraint_name )?
   (   'NOT'?   'NULL'
   | 'UNIQUE'
   | 'PRIMARY'  'KEY'
   | references_clause
  |  constraint_state?
  | 'CHECK'   '('  condition  ')'   constraint_state?   precheck_state?
   )
  ;

inline_external_table
    : 'EXTERNAL'  ' '(' ' ' '(' ' column_definition '','' ' ')' ' inline_external_table_properties ' ')' '
  ;

inline_external_table_properties
    : 'TYPE'   access_driver_type?  external_table_data_props
   ( 'REJECT'  'LIMIT'   (  integer | 'UNLIMITED'   )
  ;

inline_ref_constraint
    : (  'SCOPE'  'IS'  ( schema '.' )? scope_table
  | 'WITH'  'ROWID'
   | ( 'CONSTRAINT'  constraint_name )?
   references_clause
    constraint_state?
   )
  ;

inmemory_attributes
    : inmemory_memcompress?   inmemory_priority?   inmemory_distribute?   inmemory_duplicate?
  ;

inmemory_clause
    : '('  'INMEMORY'   inmemory_attributes?  ( 'TEXT'   '('   '('  quoted_name ')' ','
   |  '(' quoted_name 'USING'  quoted_name ')' ','  ')'  )?  ')'
  | 'NO'  'INMEMORY'
   ;

inmemory_column_clause
    : '('   (   '('  'INMEMORY'  (  '('  'ALL'   ')'  )?  inmemory_memcompress?   ')'
   | 'NO'  'INMEMORY'  (  '('  'ALL'   ')'  )?  )
    '('  column ( ',' column )? +  ')'   ')' +
  ;

inmemory_distribute
  : 'DISTRIBUTE'  ( 'AUTO'  | 'BY'   (  'ROWID'  'RANGE'  | 'PARTITION'  | 'SUBPARTITION'   ) )?
   ( 'FOR'  'SERVICE'   (  'DEFAULT'  | 'ALL'  | service_name | 'NONE'   ) )?
  ;

inmemory_duplicate
  : 'DUPLICATE'  | 'DUPLICATE'  'ALL'  | 'NO'  'DUPLICATE'
   ;

inmemory_memcompress
  : 'MEMCOMPRESS'  'FOR'   (  'DML'  | 'QUERY'  ( 'LOW'  | 'HIGH'  )? | 'CAPACITY'  ( 'LOW'  | 'HIGH'  )?  )
  | 'NO'  'MEMCOMPRESS'
   | 'MEMCOMPRESS'  'AUTO'
   ;

inmemory_priority
  : 'PRIORITY'   (  'NONE'  | 'LOW'  | 'MEDIUM'  | 'HIGH'  | 'CRITICAL'   )
  ;

inmemory_table_clause
  : (  (  'INMEMORY'   inmemory_attributes?   ) |  (  'NO'  'INMEMORY'   ) )?
   inmemory_column_clause?
  ;

inner_cross_join_clause
    : (   'INNER'?   'JOIN'  table_reference
    (  'ON'  condition
   | 'USING'   '(' column ( ',' column )* ')'
    )
  |  (  'CROSS'
    | 'NATURAL'   'INNER'? 
    )
   'JOIN'  table_reference
   )
  ;

in_paths_clause
    : 'IN'   '('  path_variable ( ',' path_variable )*  ')'
  ;

insert_into_clause
  : 'INTO'  dml_table_expression_clause  t_alias?
  (  '(' column ( ',' column )* ')'  )?
  ;

insert_op
  : 'INSERT'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'REPLACE'   ) 'ON'  'EXISTING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'REMOVE'  | 'NULL'   ) 'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'EMPTY'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'ERROR'  )?
  ;

insert_set_clause
    : 'SET'   '('  column_value_pairs |  '('  column_value_pairs ( ',' column_value_pairs )*  ')'
  ;

insert_values_clause
  : 'VALUES'   '('   (   (  expr | 'DEFAULT'   ) ( ','  (  expr | 'DEFAULT'   ) )* | subquery )  ')'
   ( ','  '('   (  (  expr | 'DEFAULT'   ) ( ','  (  expr | 'DEFAULT'   ) )* | subquery ) ')'  )*

instance_clauses
    : (  'ENABLE'  | 'DISABLE'   ) 'INSTANCE'  'instance_name'
  ;

instances_clause
  : 'INSTANCES'  '='  (   '('  'instance_name' ( ',' 'instance_name' )*  ')'
   | 'ALL'  ( 'EXCEPT'   '('  'instance_name' ( ',' 'instance_name' )*  ')'  )?  )
  ;

integer
  : ( '+' | '-' )? digit digit*
  ;

intersect_op
  : 'INTERSECT'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'NULL'  )?
  ;

interval_day_to_second
  : 'INTERVAL'  ' (  integer | integer time_expr | time_expr  )'
   (   (  'DAY'  | 'HOUR'  | 'MINUTE'   ) (  '(' leading_precision ')'  )?
  | 'SECOND'  (  '(' leading_precision ( ',' fractional_seconds_precision )? ')'  )?
   )
  ( 'TO'   (  'DAY'  | 'HOUR'  | 'MINUTE'  | 'SECOND'  (  '(' fractional_seconds_precision ')'  )?  ) )?
  ;

interval_year_to_month
  : 'INTERVAL'  'integer ( - integer )? '
   (  'YEAR'  | 'MONTH'   ) (  '(' precision ')'  )? ( 'TO'   (  'YEAR'  | 'MONTH'   ) )?
  ;

into_clause
  : 'INTO'  ( schema '.' )? table
  ;

invoker_rights_clause
  : 'AUTHID'   (  'CURRENT_USER'  | 'DEFINER'   )
  ;

is_json_condition
  : expr 'IS'   'NOT'?   'JSON'   IS_JSON_modifier_list?  IS_JSON_args
  ;

is_json_args
     : (   '(' ( 'FORMAT'  'JSON'  )? (  '('   (  'STRICT'  | 'LAX'   )  ')'  )? (  (  'ALLOW'  | 'DISALLOW'   ) 'SCALARS'  )?
   (  (  'WITH'  | 'WITHOUT'   ) 'UNIQUE'  'KEYS'  )?  ')'
   |
    '('  'VALIDATE'  ( 'CAST') ? ( 'USING') ? schema  ')'
   )
  ;

is_json_modifier
  : 'VALUE'  | JSON_type_modifier
  ;

is_json_modifier_list
    : (  '('  IS_JSON_modifier ( ',' IS_JSON_modifier)*  ')'  | IS_JSON_modifier  )
  ;

is_label_declaration
  : 'IS'  label_expression
  ;

isolate_keystore
  : 'ISOLATE'  'KEYSTORE'  'INDENTIFIED'  'BY'  isolated_keystore_password
  'FROM'  'ROOT'  'KEYSTORE'  ( 'FORCE'  'KEYSTORE'  )?
  'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | united_keystore_password  )
  ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

join_clause
  : table_reference
   ( inner_cross_join_clause | outer_join_clause | cross_outer_apply_clause )+
  ;

join_path_clause
  : 'JOIN'  'PATH'  join_path_name 'ON'  join_condition
  ;

json_array_content
     : (  JSON_ARRAY_enumeration_content | JSON_ARRAY_query_content  )

json_array_element
  : expr  format_clause?
  ;

json_array_enumeration_content
     : '('  ',' ( JSON_ARRAY_element )*  ')'
    JSON_on_null_clause?   JSON_returning_clause?
    'STRICT'? 

json_array_size
  : ( *)? | max_size
  ;

json_array_spec
  : 'ARRAY'   '('   '(' json_scalar_spec ')'   (  'ALLOW'  | 'DISALLOW'  'NULL'   )  '(' ',' array_dimension  ')'  ','  'SORT'?    ')'
  ;

json_collection_table
  : ( 'WITH'  'ETAG'  )?
  (  '('  expression_column ( ',' expression_column )*
   ',' constraint ( ',' constraint )*  ')'  )?
   physical_properties?   table_properties?
  ;

json_column_definition
  : JSON_exists_column
  | JSON_query_column
  | JSON_value_column
  | JSON_nested_path
  | ordinality_column
  ;

json_columns_clause
  : 'COLUMNS'   '('  JSON_column_definition 'TRUNCATE'  ( ',' JSON_column_definition )*  ')'
  ;

json_exists_column
  : column_name  JSON_value_return_type?
  'EXISTS'   'PATH'?    JSON_path?   JSON_exists_on_error_clause?
   JSON_exists_on_empty_clause?
  ;

json_exists_on_empty_clause
    : (  'ERROR'  | 'TRUE'  | 'FALSE'   ) 'ON'  'EMPTY'
   ;

json_exists_on_error_clause
    : (  'ERROR'  | 'TRUE'  | 'FALSE'   ) 'ON'  'ERROR'
   ;

json_modifier_list
     : '('  JSON_type_modifier ( ',' JSON_type_modifier )* ')'
   | JSON_type_modifier
  ;

json_modifier_spec
    : 'OBJECT'
    | json_array_spec
   | json_scalar_spec_list
  ;

json_nested_path
  : 'NESTED'   'PATH'?   JSON_path JSON_columns_clause
  ;

json_object_content
    : '('  '*' | entry*  ')'
    JSON_on_null_clause?   JSON_returning_clause?
    'STRICT'? 
   ( 'WITH'  'UNIQUE'  'KEYS'  )?
  ;

json_on_null_clause
    : (  'NULL'  | 'ABSENT'   ) 'ON'  'NULL'
   ;

json_parameters
     : (  'TABLESPACE'  tablespace
  | storage_clause
  |  '('   ( 'CHUNK'  | 'PCTVERSION'  | 'FREEPOOLS'  )  integer  ')'
  | 'RETENTION'
     )+
  ;

json_passing_clause
  : 'PASSING'  expr 'AS'  identifier ( ',' expr 'AS'  identifier )*
  ;

json_path
  : JSON_basic_path_expression | JSON_relative_object_access
  ;

json_property_graph_object_access_expr
  : element_variable.property_name .  '(' json_prop_graph_obj_access_step ')'
  .  json_item_method?
  ;

json_prop_graph_obj_access_step
    : (  json_object_key | array_step  )
  ;

json_query_column
  : column_name JSON_query_return_type 'FORMAT'  'JSON'
    (  '(' 'ALLOW'  | 'DISALLOW'  ')'  'SCALARS'  )?  JSON_query_wrapper_clause?
   'PATH'  JSON_path  JSON_query_on_error_clause?

json_query_on_empty_clause
    : (  'ERROR'
   | 'NULL'
   | 'EMPTY'
   | 'EMPTY'  'ARRAY'
   | 'EMPTY'  'OBJECT'
    ) 'ON'  'EMPTY'
   ;

json_query_on_error_clause
    : (  'ERROR'
   | 'NULL'
   | 'EMPTY'
   | 'EMPTY'  'ARRAY'
   | 'EMPTY'  'OBJECT'
    ) 'ON'  'ERROR'
   ;

json_query_on_mismatch_clause
     : '('  'ERROR'  | 'NULL'   ')'  'ON'  'MISMATCH'
   ;

json_query_quotes_clause
     : (  'KEEP'  | 'OMIT'   ) 'QUOTES'  ( 'ON'  'SCALAR'  'STRING'  )?
  ;

json_query_return_type
     : (  VARCHAR2 (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  )?
  | 'CLOB'  ( reference | value )?
  | 'BLOB'  ( reference | value )?
  | 'JSON'
   | 'VECTOR'   )
  ;

json_query_returning_clause
  : ( 'RETURNING'  JSON_query_return_type )? (  (  'ALLOW'  | 'DISALLOW'   ) 'SCALARS'  )?
   'PRETTY'?    'ASCII'? 
  ;

json_query_wrapper_clause
  : 'WITHOUT'   'ARRAY'?   'WRAPPER'
   | 'WITH'  ( 'UNCONDITIONAL'  | 'CONDITIONAL'  )?  'ARRAY'?   'WRAPPER'
   ;

json_relative_object_access
  : JSON_object_key  array_step?
    (  '.' JSON_object_key  array_step?   )+
  ;

json_returning_clause
  : 'RETURNING'  VARCHAR2  (  (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  )?
   ( 'WITH'  'TYPENAME'  )?
  | 'CLOB'  ( reference | value )?
  | 'BLOB'  ( reference | value )?
  | 'JSON'
   | json_type_specification
   )
  ;

json_scalar_modifier
  : 'NUMBER'
    | 'STRING'
    | 'BINARY_DOUBLE'
    | 'BINARY_FLOAT'
    | 'DATE'
    | 'TIMESTAMP'  ( 'WITH'  'TIME'  'ZONE'  )?
   | 'NULL'
    | 'BOOLEAN'
    | 'BINARY'
    | 'INTERVAL'   (  'YEAR'  'TO'  'MONTH'  | 'DAY'  'TO'  'SECOND'   )
  ;

json_scalar_spec_list
     : '('  json_scalar_spec_item  ')' ( ',' json_scalar_spec_item )* 'COLUMN'
   ;

json_scalar_spec_item
    : 'SCALAR'  json_scalar_spec
  ;

json_storage_clause
    : 'JSON'   '('  json_column …  ')'  'STORE'  'AS'
     '('   '('   '('  json_parameters  ')'
   |  LOB_segname?  (  '('  json_parameters  ')' )?
    ')'   ')'
  ;

json_table_on_empty_clause
    : (  'ERROR'  | 'NULL'  | 'DEFAULT'  literal  ) 'ON'  'EMPTY'
   ;

json_table_on_error_clause
    : (  'ERROR'  | 'NULL'  | 'DEFAULT'  literal  ) 'ON'  'ERROR'
   ;

json_transform_returning_clause
  : 'RETURNING'   (
   VARCHAR2 (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  )?
   | 'CLOB'  ( reference | value )?
   | 'BLOB'  ( reference | value )?
   | 'JSON'
    | 'BOOLEAN'
    | 'VECTOR'
     )
  ;

json_type_column
  : column_name json_type_specification
  ;

json_type_modifier
  : 'ARRAY'  | 'OBJECT'  | 'SCALAR'  ( JSON_scalar_modifier)?
  ;

json_type_specification
  : 'JSON'  (
    (   '('   (  JSON_type_modifier_list | JSON_array_modifier | JSON_modifier_limit  )  ')'   ')'
   | JSON_type_modifier ( JSON_modifier_limit)?  )
   )?
  ;

json_type_modifier_list
  : JSON_type_modifier( ',' JSON_type_modifier)* ( JSON_modifier_limit)?
  ;

json_modifier_limit
  : 'LIMIT'  max_size
  ;

json_value_column
  : column_name  JSON_value_return_type?   'TRUNCATE'? 
    'PATH'?    JSON_path?   JSON_value_on_error_clause?
    JSON_value_on_empty_clause?
    JSON_value_on_mismatch_clause?
  ;

json_value_mapper_clause
  : 'USING'  'CASE_SENSITIVE'  'MAPPING'
   ;

json_value_on_empty_clause
    : (  'ERROR'  | 'NULL'  | 'DEFAULT'  literal  ) 'ON'  'EMPTY'
   ;

json_value_on_error_clause
    : (  'ERROR'  | 'NULL'  | 'DEFAULT'  literal  ) 'ON'  'ERROR'
   ;

json_value_on_mismatch_clause
  : JSON_value_on_mismatch (
    '('  'IGNORE'  | 'ERROR'  | 'NULL'   ')'
   'ON'  'MISMATCH'
    (  '('   '(' 'MISSING'  'DATA'  ')'  |  '(' 'EXTRA'  'DATA'  ')'  |  '(' 'TYPE'  'ERROR'  ')'   ')'  )?
    )+
  ;

json_value_return_object_instance
  : object_type_name  JSON_value_mapper_clause?
  ;

json_value_return_type
    : (  VARCHAR2 (  '('  size ( 'BYTE'  | 'CHAR') ?  ')'  'TRUNCATE'  )?
  | 'CLOB'
   |  '('  'NUMBER'  (  '('  precision ( ',' scale)?  ')'  )?
  |  (  'ALLOW'  | 'DISALLOW'   )  'BOOLEAN'?   'TO'  'NUMBER'  ( 'CONVERSION') ?  ')'
  | 'DATE'  (  (  'TRUNCATE'  | 'PRESERVE'   ) 'TIME'  )?
  | 'TIMESTAMP'  ( 'TIMESTAMP'  'WITH'  'TIME'  'ZONE'  )?
  | 'BOOLEAN'
   | 'SDO_GEOMETRY'
   | JSON_value_return_object_instance
  | 'VECTOR'
     )
  ;

json_value_returning_clause
    : 'RETURNING'  JSON_value_return_type  'ASCII'? 
  ;

keep_op
  : 'KEEP'   '('  pathExpr  ')'  ( ',' pathExpr )*
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'MISSING'  )?
  ;

key_clause
  : 'KEY'   (  ( '(' )? attribute ( ')' )? |  '('  attribute ( ',' attribute)*  ')'   )
  ;

key_value_clause
    : 'KEY'?   string  '('  ':' | 'IS'   ')'
    (   '('  column_name  ')'   column_tags_clause?
   |  '('  duality_view_subquery  ')'  |  duality_view_subquery?
    )
   | 'UNNEST'   '('  duality_view_subquery }
  ;

key_management_clauses
    : (  set_key
  | create_key
  | use_key
  | set_key_tag
  | export_keys
  | import_keys
  | migrate_key
  | reverse_migrate_key
  | move_keys
   )
  ;

keystore_clause
  : 'KEYSTORE'  'IDENTIFIED'  'BY'  ( '('  'EXTERNAL'  'STORE'   ')'  | keystore_password )?
   ( 'NO'  'REKEY'  )?
  ;

keystore_management_clauses
    : (  create_keystore
  | open_keystore
  | close_keystore
  | backup_keystore
  | alter_keystore_password
  | merge_into_new_keystore
  | merge_into_existing_keystore
  | isolate_keystore
  | unite_keystore
   )
  ;

label
  : identifier
  ;

label_disjunction
    : (  label_expression | label  )
  ;

label_expression
    : (  label | label_disjunction  )
  ;

lead_lag_clause
  : 'HIERARCHY'  hierarchy_ref 'OFFSET'  offset_expr
   (  (
   'WITHIN'   (  'LEVEL'  | 'PARENT'   )
   | 'ACROSS'  'ANCESTOR'  'AT'  'LEVEL'  level_ref ( 'POSITION'  'FROM'   (  'BEGINNING'  | 'END'   )
    )
   )?
  ;

lead_lag_expression
  : lead_lag_function_name  '('  calc_meas_expression  ')'  'OVER'   '('  lead_lag_clause  ')'
  ;

lead_lag_function_name
    : (  'LAG'  | 'LAG_DIFF'  | 'LAG_DIFF_PERCENT'  | 'LEAD'  | 'LEAD_DIFF'  | 'LEAD_DIFF_PERCENT'   )
  ;

letter
    : (  upper_letter | lower_letter  )
  ;

level_clause
  : 'LEVEL'  level 'IS'
     (  level_table '.'level_column
   |  '(' level_table '.'level_column
   ( ',' level_table '.'level_column )*
    ')'
    ) ( 'SKIP'  'WHEN'  'NULL'  )?
  ;

level_group_type
  : 'DYNAMIC'  | 'MATERIALIZED'  ( 'USING'  ( schema '.')? table )?
  ;

level_hier_clause
    : '('  level ( 'CHILD'  'OF'  level )*  ')'
  ;

level_member_literal
  : level_ref  (  pos_member_keys | named_member_keys  )
  ;

level_specification
    : '('  ( ( dim_name. )? hier_name. )? level_name  ')'
  ;

levels_clause
    : 'LEVELS'   '(' level_specification* ')'  level_group_type
  ;

list_partition_desc
  : 'PARTITION'  partition?
  list_values_clause
  table_partition_description
   (  '('  range_subpartition_desc ( ',' range_subpartition_desc)*
   | list_subpartition_desc',' ( ',' list_subpartition_desc)*
   | individual_hash_subparts ( ',' individual_hash_subparts)*
    ')'
   | hash_subparts_by_quantity
   )?
  ;

list_partitions
  : 'PARTITION'  'BY'  'LIST'   '('  column ( ',' column)*  ')'
  ( 'AUTOMATIC'  ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace )*  ')'  )? )?
   '(' 'PARTITION'   partition?
   list_values_clause table_partition_description
   ( ',' 'PARTITION'   partition?
   list_values_clause table_partition_description
    external_part_subpart_data_props?
   )*
   ')'
  ;

list_partitionset_clause
  : 'PARTITIONSET'  'BY'  'LIST'   '(' column ')'
   'PARTITION'  'BY'  'CONSISTENT'  'HASH'   '(' column ( ',' column)* ')'
   ( 'SUBPARTITION'  'BY'   (   (  'RANGE'  | 'HASH'   )  '(' column ( ',' column)* ')'
   | 'LIST'   '(' column ')'
    )
    subpartition_template?
   )?
   'PARTITIONS'  'AUTO'   '('  list_partitionset_desc ( ',' list_partitionset_desc)*  ')'
  ;

list_partitionset_desc
  : 'PARTITIONSET'  partition_set list_values_clause
   ( 'TABLESPACE'  'SET'  tablespace_set )?
    LOB_storage_clause?
   ( 'SUBPARTITIONS'  'STORE'  'IN'   '('  tablespace_set …  ')'  )?
  ;

list_subpartition_desc
  : 'SUBPARTITION'  subpartition? list_values_clause
   read_only_clause? indexing_clause? partitioning_storage_clause?
   external_part_subpart_data_props?
  ;

list_values
  : list_values
   (   (  literal | 'NULL'   ) ( ','  (  literal | 'NULL'   ) )*  )
  |  (   '('   (  literal | 'NULL'   ) ( ','  (  literal | 'NULL'   ) )*  ')'
   ( ','  '('   (  literal | 'NULL'   ) ( ','  (  literal | 'NULL'   ) )*  ')'  )?  )
  ;

list_values_clause
  : 'VALUES'   '('  list_values | 'DEFAULT'   ')'
  ;

listagg_overflow_clause
    : (  'ON'  'OVERFLOW'  'ERROR'   )
  |
   (  'ON'  'OVERFLOW'  'TRUNCATE'  'truncation_indicator' (  (  'WITH'  | 'WITHOUT'   ) 'COUNT'  )?  )
  ;

lob_compression_clause
    : (  'COMPRESS'  ( 'HIGH'  | 'MEDIUM'  | 'LOW'  )?
  | 'NOCOMPRESS'
    )
  ;

lob_deduplicate_clause
    : (  'DEDUPLICATE'
   | 'KEEP_DUPLICATES'
    )
  ;

lob_parameters
    : (   (  'ENABLE'  | 'DISABLE'   ) 'STORAGE'  'IN'  'ROW'
    | 'CHUNK'  integer
   | 'PCTVERSION'  integer
   | 'FREEPOOLS'  integer
   | LOB_retention_clause
   | LOB_deduplicate_clause
   | LOB_compression_clause
   |  (  'ENCRYPT'  encryption_spec | 'DECRYPT'   )
   |  (  'CACHE'  | 'NOCACHE'  | 'CACHE'  'READS'   )  logging_clause?
   )+
  ;

lob_partition_storage
  : 'PARTITION'  partition
  ( LOB_storage_clause | varray_col_properties )+
   (  '(' 'SUBPARTITION'  subpartition
   ( LOB_partitioning_storage | varray_col_properties )+
    ')'
  )?
  ;

lob_partitioning_storage
  : 'LOB'   '(' LOB_item ')'  'STORE'  'AS'  ( 'BASICFILE'  | 'SECUREFILE') ?
   ( LOB_segname (  '('  'TABLESPACE'  tablespace | 'TABLESPACE'  'SET'  tablespace_set  ')'  )?
   |  '('  'TABLESPACE'  tablespace | 'TABLESPACE'  'SET'  tablespace_set  ')'
   )?
  ;

lob_rename_parameters
  : ( 'PARTITION'  | 'SUBPARTITION'  )? old_segment_name 'TO'  new_segment_name
  ;

lob_retention_storage
  : 'RETENTION'  ( 'MAX'  | 'MIN'  integer | 'AUTO'  | 'NONE'  )?
  ;

lob_storage_clause
  : 'LOB'
    (   '(' LOB_item ( ',' LOB_item )* ')'
   'STORE'  'AS'   (  ('SECUREFILE'  | 'BASICFILE'  )
   |  '(' LOB_storage_parameters ')'
    )+
  |  '(' LOB_item ')'
   'STORE'  'AS'   (   ( 'SECUREFILE'  | 'BASICFILE'  )
   | LOB_segname
   |  '(' LOB_storage_parameters ')'
    )+
   )
  ;

lob_storage_parameters
    : (  ( 'TABLESPACE'  tablespace | 'TABLESPACE'  'SET'  tablespace_set )
   | LOB_parameters storage_clause?
    )+
  | storage_clause
  ;

local_domain_index_clause
  : 'LOCAL'
    (  '('  'PARTITION'  partition ( 'PARAMETERS'   '('  'ODCI_parameters'  ')'  )?
   ( ',' 'PARTITION'  partition ( 'PARAMETERS'   '(' 'ODCI_parameters' ')'  )? )*
    ')'
   )?
  ;

local_partitioned_index
  : 'LOCAL'
   ( on_range_partitioned_table
  | on_list_partitioned_table
  | on_hash_partitioned_table
  | on_comp_partitioned_table
  )?
  ;

local_xmlindex_clause
  : 'LOCAL'
    (  '('  'PARTITION'  partition  XMLIndex_parameters_clause?
   ( ',' 'PARTITION'  partition  XMLIndex_parameters_clause?  )*
    ')'
   )?
  ;

lockdown_features
    : (  'DISABLE'  | 'ENABLE'   ) 'FEATURE'
    (   (  '='  '('  'feature' ( ',' 'feature' )*  ')'   )
  |  (  'ALL'  ( 'EXCEPT'  '='  '('  'feature' ( ',' 'feature' )*  ')'  )?  )
   )
  ;

lockdown_options
    : (  'DISABLE'  | 'ENABLE'   ) 'OPTION'
    (   (  '='  '('  'option' ( ',' 'option' )*  ')'   )
  |  (  'ALL'  ( 'EXCEPT'  '='  '('  'option' ( ',' 'option' )*  ')'  )?  )
   )
  ;

lockdown_statements
    : (  'DISABLE'  | 'ENABLE'   ) 'STATEMENT'
    (   (  '='  '('  'SQL_statement' ( ',' 'SQL_statement' )*  ')'   )
  |  (  '='  '('  'SQL_statement'  ')'  statement_clauses  )
  |  (  'ALL'  ( 'EXCEPT'  '='  '('  'SQL_statement' ( ',' 'SQL_statement' )*  ')'  )?  )
   )
  ;

logfile_clause
  : 'LOGFILE'
   ( 'GROUP'  integer )? file_specification
   ( ',' ( 'GROUP'  integer )? file_specification )*
  ;

logfile_clauses
     : (  'ARCHIVELOG'   'MANUAL'? 
   | 'NOARCHIVELOG'
   |  'NO'?   'FORCE'  'LOGGING'
     )
  ;

logfile_descriptor
    : (  'GROUP'  integer
  |  '(' 'filename' ( ',' 'filename' )* ')'
  | 'filename'
   )
  ;

logical_replication_clause
    : (
   'DISABLE'  'LOGICAL'  'REPLICATION'
    | 'ENABLE'  'LOGICAL'  'REPLICATION'  (  '('   (  'ALL'  'KEYS'  | 'ALLOW'  'NOVALIDATE'  'KEYS'   )
   |  '('  'NO'?   'PARTIAL'  'JSON'   ')'   ')' )*
    )
  ;

lost_write_protection
  : (  (  'ENABLE'  | 'REMOVE'  | 'SUSPEND'   ) )? 'LOST'  'WRITE'  'PROTECTION'
   ;

logging_clause
    : (  'LOGGING'  | 'NOLOGGING'  | 'FILESYSTEM_LIKE_LOGGING'   )
  ;

lower_bound
    : '('  unsigned_integer  ')'
  ;

main_model
  : ( 'MAIN'  main_model_name )?
  model_column_clauses
   cell_reference_options?
  model_rules_clause
  ;

managed_standby_recovery
  : 'RECOVER'
    (  'MANAGED'  'STANDBY'  'DATABASE'
    (  (  'USING'  'ARCHIVED'  'LOGFILE'
    | 'DISCONNECT'  ( 'FROM'  'SESSION') ?
   | 'NODELAY'
    | 'UNTIL'  'CHANGE'  integer
   | 'UNTIL'  'CONSISTENT'
    | 'USING'  'INSTANCES'  ( 'ALL'  | integer )
   | parallel_clause
    )+
   | 'FINISH'
    | 'CANCEL'
    )?
  | 'TO'  'LOGICAL'  'STANDBY'   (  db_name | 'KEEP'  'IDENTITY'   )
   )
  ;

mapping_table_clauses
    : (  'MAPPING'  'TABLE'  | 'NOMAPPING'   )
  ;

materialized_view_props
    : column_properties?
   table_partitioning_clauses?
  ( 'CACHE'  | 'NOCACHE'  )?
   parallel_clause?
   build_clause?
  ;

maximize_standby_db_clause
  : 'SET'  'STANDBY'  'DATABASE'  'TO'  'MAXIMIZE'
    (  'PROTECTION'  | 'AVAILABILITY'  | 'PERFORMANCE'   )
  ;

maxsize_clause
  : 'MAXSIZE'   (  'UNLIMITED'  | size_clause  )
  ;

meas_aggregate_clause
  : 'AGGREGATE'  'BY'  aggr_function
  ;

measure_ref
  : ( MEASURES. )? meas_name
  ;

measures_clause
  : 'MEASURES'   '('  av_measure ( ',' av_measure)*  ')'
  ;

member_expression
    : (  level_member_literal
   | hier_navigation_expression
   | 'CURRENT'  'MEMBER'
    | 'NULL'
    | 'ALL'
    )
  ;

member_set
     : (  member_to_set_func
   | set_to_set_func
   | hier_member_set  )
  ;

member_to_set_func
  : hier_ancestors | hier_descendants | hier_siblings
   | hier_children | hier_level_members
  ;

memoptimize_read_clause
  : (  (   '(' 'MEMOPTIMIZE'  'FOR'  'READ'  ')'  |  '(' 'NO'  'MEMOPTIMIZE'  'FOR'  'READ'  ')'   ) )?
  ;

memoptimize_write_clause
  : (  (   '(' 'MEMOPTIMIZE'  'FOR'  'WRITE'  ')'  |  '(' 'NO'  'MEMOPTIMIZE'  'FOR'  'WRITE'  ')'   ) )?
  ;

merge_insert_clause
    : 'WHEN'  'NOT'  'MATCHED'  'THEN'
    'INSERT'
     (  (  '(' column ( ',' column )* ')'  )?
   'VALUES'   '('  (  expr | 'DEFAULT'   )
   ( ','  (  expr | 'DEFAULT'   ) )*
    ')'  |
   'SET'  column_value_pairs  )
    where_clause?
  ;

merge_into_existing_keystore
  : 'MERGE'  'KEYSTORE'  'keystore1_location' ( 'IDENTIFIED'  'BY'  keystore1_password )?
   'INTO'  'EXISTING'  'KEYSTORE'  'keystore2_location'
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore2_password  )
   'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )?
  ;

merge_into_new_keystore
  : 'MERGE'  'KEYSTORE'  'keystore1_location' ( 'IDENTIFIED'  'BY'  keystore1_password )?
   'AND'  'KEYSTORE'  'keystore2_location' ( 'IDENTIFIED'  'BY'  keystore2_password )?
   'INTO'  'NEW'  'KEYSTORE'  'keystore3_location' 'IDENTIFIED'  'BY'
     (  'EXTERNAL'  'STORE'  | keystore3_password  )
  ;
  ;

merge_op
  : 'MERGE'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'MISMATCH'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'EMPTY'  )?
  ;
  ;

merge_table_partitions
  : 'MERGE'  'PARTITIONS'  partition_or_key_value
    (  ',' partition_or_key_value ( ',' partition_or_key_value )*
   | 'TO'  partition_or_key_value  )
   ( 'INTO'  partition_spec )?
    filter_condition?
    dependent_tables_clause?
    update_index_clauses?
    parallel_clause?
    'ONLINE'? 
    allow_disallow_clustering?
  ;
  ;

merge_table_subpartitions
  : 'MERGE'  'SUBPARTITIONS'  subpartition_or_key_value
    (  ',' subpartition_or_key_value ( ',' subpartition_or_key_value )*
   | 'TO'  subpartition_or_key_value  )
   ( 'INTO'   (  range_subpartition_desc
   | list_subpartition_desc
    )
   )?
    filter_condition?
    dependent_tables_clause?
    update_index_clauses?
    parallel_clause?
    'ONLINE'? 
    allow_disallow_clustering?
  ;

merge_update_clause
    : 'WHEN'  'MATCHED'  'THEN'
    'UPDATE'  'SET'  column '='  (  expr | 'DEFAULT'   )
   ( ',' column '='  (  expr | 'DEFAULT'   ) )*
   column_value_pairs
    where_clause?
   ( 'DELETE'  where_clause )?
  ;

migrate_key
    : (  'USE'  | 'SET'   )  'ENCRYPTION'?   'KEY'  'key_id'
   'IDENTIFIED'  'BY'  HSM_auth_string
   ( 'FORCE'  'KEYSTORE'  )?
   'MIGRATE'  'USING'  software_keystore_password
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

mining_analytic_clause
    : query_partition_clause?   order_by_clause?
  ;

mining_attribute_clause
  : 'USING'
    (  *
  |  (  ( schema '.' )? table . *
   | expr ( 'AS'  alias )?
    )
   ( ','  (  ( schema '.' )? table . *
   | expr ( 'AS'  alias )?
    )
   )*
   )
  ;

minus_op
  : 'MINUS'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'NULL'  )?
  ;

model_clause
  : 'MODEL'
     cell_reference_options?
    return_rows_clause?
   reference_model*
  main_model
  ;

model_column_clauses
  : ( 'PARTITION'  'BY'   '(' expr  c_alias?  ( ',' expr c_alias? )* ')'  )?
  'DIMENSION'  'BY'   '(' expr c_alias? ( ',' expr c_alias? )* ')'
  'MEASURES'  '(' expr c_alias? ( ',' expr c_alias? )* ')'
  ;

model_iterate_clause
  : 'ITERATE'  '('  number  ')'  ( 'UNTIL'  '('  condition  ')'  )?
  ;

model_rules_clause
  : ( 'RULES'
   (  (  'UPDATE' | 'UPSERT'  'ALL'?   ) )?
   (  (  'AUTOMATIC' | 'SEQUENTIAL'  ) 'ORDER' )?
    model_iterate_clause?
  )?
   '('  (  (  'UPDATE' | 'UPSERT'  'ALL'?   ) )?
  cell_assignment  order_by_clause?  '=' expr
   ( ',' (  (  'UPDATE' | 'UPSERT'  'ALL'?   ) )?
   cell_assignment  order_by_clause?  '=' expr
   )*
   ')'
  ;

modified_external_table
    : 'EXTERNAL' 'MODIFY' modify_external_table_properties
  ;

modify_col_properties
  : column  datatype?  ( 'RESERVABLE' | 'NOT' 'RESERVABLE' )?
   ( 'DOMAIN'  domain_owner?  . domain_name )?
   ( 'COLLATE' column_collation_name )?
   ( default_clause | identity_clause | 'DROP' 'IDENTITY' )?
   (  (  'ENCRYPT' encryption_spec  ) | 'DECRYPT' )?
   inline_constraint*
    LOB_storage_clause?
    alter_XMLSchema_clause?
    annotations_clause?
  ;

modify_col_substitutable
  : 'COLUMN' column
   'NOT'?   'SUBSTITUTABLE' 'AT' 'ALL' 'LEVELS'
    'FORCE'? 
  ;

modify_col_visibility
  : column  (  'VISIBLE' | 'INVISIBLE'  )
  ;

modify_collection_retrieval
  : 'MODIFY' 'NESTED' 'TABLE' collection_item
  'RETURN' 'AS'  (  'LOCATOR' | 'VALUE'  )
  ;

modify_column_clauses
  : 'MODIFY'
    (   (  modify_col_properties | modify_virtcol_properties  )
   ( ',' modify_col_properties | modify_virtcol_properties )*
  |  '('  modify_col_visibility ( ',' modify_col_visibility )*  ')'
  | modify_col_substitutable
  | modify_domain
   )
  ;

modify_external_table_properties
  : 'DEFAULT' 'DIRECTORY' directory
   ( 'LOCATION' '(' directory ':' 'location_specifier )' )?
   ( 'ACCESS' 'PARAMETERS'
   ( 'BADFILE' filename )?
   ( 'LOGFILE' filename )?
   ( 'DISCARDFILE' filename )? )?
   ( 'REJECT' 'LIMIT' ( integer | 'UNLIMITED' ) )?
  ;

modify_filegroup_clause
  : 'MODIFY' 'FILEGROUP' filegroup_name
   'SET' '( file_type. )? property_name' '=' 'property_value'
  ;

modify_hash_partition
  : 'MODIFY' partition_extended_name
    (  partition_attributes
   | coalesce_table_subpartition
   | alter_mapping_table_clause
   |  'REBUILD'?   'UNUSABLE' 'LOCAL' 'INDEXES'
    | read_only_clause
   | indexing_clause
    )
  ;

modify_index_default_attrs
  : 'MODIFY' 'DEFAULT' 'ATTRIBUTES'
    ( 'FOR' 'PARTITION' partition )?
    (  physical_attributes_clause
   | 'TABLESPACE' ( tablespace | 'DEFAULT' )
   | logging_clause
    )+
  ;

modify_index_partition
  : 'MODIFY' 'PARTITION' partition
   (   (  deallocate_unused_clause
   | allocate_extent_clause
   | physical_attributes_clause
   | logging_clause
   | index_compression
    )+
  | 'PARAMETERS'  '(' 'ODCI_parameters' ')'
  | 'COALESCE'  'CLEANUP'    parallel_clause?
  | 'UPDATE' 'BLOCK' 'REFERENCES'
   | 'UNUSABLE'
    )
  ;

modify_index_subpartition
  : 'MODIFY' 'SUBPARTITION' subpartition
   (  'UNUSABLE'
   | allocate_extent_clause
  | deallocate_unused_clause
   )
  ;

modify_list_partition
  : 'MODIFY' partition_extended_name
    (  partition_attributes
   |  (  'ADD' | 'DROP'  ) 'VALUES'  '('  list_values  ')'
   |  (  add_range_subpartition
   | add_list_subpartition
   | add_hash_subpartition
    )
   | coalesce_table_subpartition
   |  'REBUILD'   'UNUSABLE' 'LOCAL' 'INDEXES'
    | read_only_clause
   | indexing_clause
    )
  ;

modify_lob_parameters
    : (  storage_clause
  | 'PCTVERSION' integer
  | 'FREEPOOLS' integer
  | 'REBUILD' 'FREEPOOLS'
   | LOB_retention_clause
  | LOB_deduplicate_clause
  | LOB_compression_clause
  |  'ENCRYPT' encryption_spec
  | 'DECRYPT'
  | ( 'CACHE'
   | ( 'NOCACHE' | 'CACHE' 'READS' )  logging_clause?
   )
  | allocate_extent_clause
  | shrink_clause
  | deallocate_unused_clause
   )+
  ;

modify_lob_storage_clause
  : 'MODIFY' 'LOB'  '(' LOB_item ')'
    '(' modify_LOB_parameters ')'
  ;

modify_mv_column_clause
  : 'MODIFY'  '('  column ( 'ENCRYPT' encryption_spec
   | 'DECRYPT' )?
    ')'
  ;

modify_opaque_type
  : 'MODIFY' 'OPAQUE' 'TYPE' anydata_column
  'STORE'  '('  type_name ( ',' type_name )*  ')'  'UNPACKED'
   ;

modify_partitionset
  : 'MODIFY' 'PARTITIONSET' partition_set 'ADD' 'VALUES'  '('   '('  value  ')' ( ',' value)* ')'
  ;

modify_range_partition
  : 'MODIFY' partition_extended_name
    (  partition_attributes
   |  (  add_range_subpartition
   | add_hash_subpartition
   | add_list_subpartition
    )
   | coalesce_table_subpartition
   | alter_mapping_table_clause
   |  'REBUILD'   'UNUSABLE' 'LOCAL' 'INDEXES'
    | read_only_clause
   | indexing_clause
    )
  ;

modify_table_default_attrs
  : 'MODIFY' 'DEFAULT' 'ATTRIBUTES'
    ( 'FOR' partition_extended_name )?
    deferred_segment_creation?
    read_only_clause?
    indexing_clause?
    segment_attributes_clause?
    table_compression?
    inmemory_clause?
   ( 'PCTTHRESHOLD' integer )?
    prefix_compression?
    alter_overflow_clause?
   (  (  'LOB'  '(' LOB_item ')'  | 'VARRAY' varray  )  '(' LOB_parameters ')'  )*
  ;

modify_table_partition
    : (  modify_range_partition
  | modify_hash_partition
  | modify_list_partition
   )
  ;

modify_table_subpartition
  : 'MODIFY'  subpartition_extended_name
   (  allocate_extent_clause
  | deallocate_unused_cluse
  | shrink_clause
  | (  (  'LOB'  LOB_item | 'VARRAY'  varray  )  '(' modify_LOB_parameters ')'  )+
  |  'REBUILD'?   'UNUSABLE'  'LOCAL'  'INDEXES'
   |  (  'ADD'  | 'DROP'   ) 'VALUES'   '('  list_values  ')'
  | read_only_clause
  | indexing_clause
   )
  ;

modify_to_partitioned
  : 'MODIFY'  ( table_partitioning_clauses | 'NONPARTITIONED'  )?
    filter_condition?
    'ONLINE'? 
   ( 'UPDATE'  'INDEXES'
    (  '('  index  (  local_partitioned_index | global_partitioned_index | 'GLOBAL'   )
   ( ',' index  (  local_partitioned_index | global_partitioned_index | 'GLOBAL'   ) )*  ')'
   )?
   )?
  ;

modify_virtcol_properties
  : column  datatype?
  ( 'COLLATE'  column_collation_name )?
  ( 'GENERATED'  'ALWAYS'  )? 'AS'   '(' column_expression ')'   'VIRTUAL'? 
  evaluation_edition_clause  unusable_editions_clause?
  ;

modify_volume_clause
  : 'MODIFY'  'VOLUME'  asm_volume
   ( 'MOUNTPATH'  'mountpath_name' )?
   ( 'USAGE'  'usage_name' )?
  ;

move_datafile_clause
  : 'MOVE'  'DATAFILE'   '('  'filename' | 'ASM_filename' | file_number  ')'
   ( 'TO'   '('  'filename' | 'ASM_filename'  ')'  )?
    'REUSE'?    'KEEP'? 
  ;

move_mv_log_clause
  : 'MOVE'  segment_attributes_clause parallel_clause?
  ;

move_partitionset
  : 'MOVE'  'PARTITIONSET'  partition_set 'TABLESPACE'  'SET'  tablespace_set
   ( 'SUBPARTITIONS'  'STORE'  'IN'   '('   '(' tablespace_set ')' ( ','"tablespace_set )*  ')'  )?
   ( 'LOB'   '('   '(' lob_column_name ')' ( ',' lob_column_name )* ')'  'STORE'  'AS'   '('  'TABLESPACE'  'SET'
     '('   '(' tablespace_set ')' ( ',' tablespace_set)*  ')'  )?
  ;

move_table_clause
  : 'MOVE'
     filter_condition?
    'ONLINE'? 
    segment_attributes_clause?
    table_compression?
    index_org_table_clause?
   (  (  lob_storage_clause | json_storage_clause | varray_col_properties  ))*
    parallel_clause?
    allow_disallow_clustering?
   ( 'UPDATE'  'INDEXES'
    (  '('  index  (  segment_attributes_clause
   | update_index_partition  )
   ( ',' index  (  segment_attributes_clause
   | update_index_partition  ) )*
    ')'
   )?
   )?
  ;

move_table_partition
  : 'MOVE'  partition_extended_name
   ( 'MAPPING'  'TABLE'  )?
    table_partition_description?
    filter_condition?
    update_index_clauses?
    parallel_clause?
    allow_disallow_clustering?
    'ONLINE'? 
  ;

move_table_subpartition
  : 'MOVE'  subpartition_extended_name  indexing_clause?
    partitioning_storage_clause?
    update_index_clauses?
    filter_condition?
    parallel_clause?
    allow_disallow_clustering?
    'ONLINE'? 
  ;

move_to_filegroup_clause
  : 'MOVE'  'FILE'  'ASM_filename' 'TO'  'FILEGROUP'  filegroup_name
  ;

move_keys
  : 'MOVE'  ( 'ENCRYPTION') ? 'KEYS'
    'TO'  'NEW'  'KEYSTORE'  keystore_location1
   'IDENTIFIED'  'BY'  keystore1_password
   'FROM'  ( 'FORCE') ? 'KEYSTORE'
    'IDENTIFIED'  'BY'  keystore_password
   ( 'WITH'  'IDENTIFIER'  'IN'
     (  'key_identifier' ( ',' 'key_identifier')* |  '('  subquery  ')'   ) )?
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier')? )? ;
  ;

multi_column_for_loop
  : 'FOR'   '(' dimension_column
   ( ',' dimension_column )* ')'
  'IN'   '('   (   '(' literal ( ',' literal )* ')'
   (  '(' literal ( ',' literal )* ')'  )*
   | subquery
    )
    ')'
  ;

multi_table_insert
    : (  'ALL'
    ( insert_into_clause ( insert_values_clause | insert_set_clause )? error_logging_clause? )+
   | conditional_insert_clause
   )  by_name_position_clause? subquery
  ;

multiset_except
  : nested_table1
  'MULTISET'  'EXCEPT'  ( 'ALL'  | 'DISTINCT'  )?
  nested_table2
  ;

multiset_intersect
  : nested_table1
  'MULTISET'  'INTERSECT'  ( 'ALL'  | 'DISTINCT'  )?
  nested_table2
  ;

multiset_union
  : nested_table1
  'MULTISET'  'UNION'  ( 'ALL'  | 'DISTINCT'  )?
  nested_table2
  ;

mv_log_augmentation
  : 'ADD'   (   (  'OBJECT'  'ID'
    | 'PRIMARY'  'KEY'
    | 'ROWID'
    | 'SEQUENCE'
     ) (  '(' column ( ',' column )* ')'  )?
   |  '(' column ( ',' column )*  ')'
    ) ( ','  (   (  'OBJECT'  'ID'
    | 'PRIMARY'  'KEY'
    | 'ROWID'
    | 'SEQUENCE'
     )
   (  '(' column ( ',' column )* ')'  )?
   |  '(' column ( ',' column )* ')'
    )
   )*
    new_values_clause?
  ;

mv_log_purge_clause
  : 'PURGE'   (  'IMMEDIATE'  ( 'SYNCHRONOUS'  | 'ASYNCHRONOUS'  )?  ')'
   | 'START'  'WITH'  datetime_expr
   ( 'NEXT'  datetime_expr
   | 'REPEAT'  'INTERVAL'  interval_expr
   )?
   | ( 'START'  'WITH'  datetime_expr )?  (  'NEXT'  datetime_expr
   | 'REPEAT'  'INTERVAL'  interval_expr
    )
    )
  ;

name
  : name_start name_continue*
  ;

name_continue
    : (  letter | digit | _  )
  ;

name_continue_lower
     : (  lower_letter | digit | _  )
  ;

name_start
    : (  letter | _  )
  ;

named_member_keys
  : '( ' attr_name '=' ( ',' attr_name '=' member_key_expr )* ')? '
  ;

nested_clause
  : table_reference  '(' 'NESTED'  ( 'PATH') ? ')'  identifier
  (
   '(' '.' ( JSON_object_key array_step )?  ')'  |
   '(' ',' JSON_basic_path_expression  ')'
  )?
   JSON_table_on_error_clause?
   JSON_table_on_empty_clause?
   JSON_columns_clause
  ;

nested_path_op
  : 'NESTED'  'PATH'  path_expr  '('  (  operation?  ( ',' operation )*)?  ')'
  ;

nested_table_col_properties
  : 'NESTED'  'TABLE'
    (  nested_item | 'COLUMN_VALUE'   )
   substitutable_column_clause?
  ( 'LOCAL'  | 'GLOBAL'  )?
  'STORE'  'AS'  storage_table
  (  '('   (   '(' object_properties ')'
   |  physical_properties?
   |  column_properties?
    )+
    ')'
  )?
  ( 'RETURN'   'AS'?    (  'LOCATOR'  | 'VALUE'   ) )?
  ;

nested_table_partition_spec
  : 'PARTITION'  partition segment_attributes_clause?
  ;

new_values_clause
    : (  'INCLUDING'  | 'EXCLUDING'   ) 'NEW'  'VALUES'
   ;

numeric_file_name
  : +diskgroup_name.filenumber.incarnation_number
  ;

object_field_name
    : object_type_name_lower
  ;

object_field_name_lower
    : ( schema_name_lower .)? simple_object_type_name_lower
  ;

object_gen_clause
  : 'JSON'   (   '(' key_value_clause ')'  ( ','  '(' key_value_clause ')' )*
   ( ',' flex_clause )?  )
  ;

object_properties
    : (   (  column | attribute  )
   ( 'DEFAULT'  expr )?
   ( inline_constraint+ | inline_ref_constraint )?
  |  (  out_of_line_constraint
   | out_of_line_ref_constraint
   | supplemental_logging_props
    )
   )
  ;

object_step
  : . (  simple_name | quoted_name | *  )
  ;

object_table
  : 'OF'
    ( schema '.' )? object_type
    object_table_substitution?
   (  '(' object_properties ')'  )?
   ( 'ON'  'COMMIT'   (  'DELETE'  | 'PRESERVE'   ) 'ROWS'  )?
    OID_clause?
    OID_index_clause?
    physical_properties?
    table_properties?
  ;

object_table_substitution
    : 'NOT'?   'SUBSTITUTABLE'  'AT'  'ALL'  'LEVELS'
   ;

object_type_col_properties
  : 'COLUMN'  column substitutable_column_clause
  ;

object_view_clause
  : 'OF'  ( schema '.' )? type_name
   (  'WITH'  'OBJECT'   (  'IDENTIFIER'  | 'ID'   )
    (  'DEFAULT'  |  '('  attribute ( ',' attribute )*  ')'   )
  | 'UNDER'  ( schema '.' )? superview
   )
  (  '('   (  out_of_line_constraint
   | attribute inline_constraint+
    ) ( ','  (  out_of_line_constraint
   | attribute inline_constraint+
    )
   )*
    ')'
  )?
  ;

oid_clause
  : 'OBJECT'  'IDENTIFIER'  'IS'
    (  'SYSTEM'  'GENERATED'  | 'PRIMARY'  'KEY'   )
  ;

oid_index_clause
  : 'OIDINDEX'   index?
   '('  (  physical_attributes_clause
   | 'TABLESPACE'  tablespace
    )+
   ')'
  ;

on_comp_partitioned_table
  : ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace )*  ')'  )?
    '('  'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?  index_subpartition_clause?
   ( ',' 'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?  index_subpartition_clause?
   )*
   ')'
  ;

one_row_per_iteration
    : (  'ONE'  'ROW'  'PER'  'VERTEX'   '('  vertex_variable  ')'
   | 'ONE'  'ROW'  'PER'  'STEP'   '('  vertex_variable',' edge_variable',' vertex_variable ')'
   )
   in_paths_clause?
  ;

on_error_clause
     : (  'ERROR'  | 'NULL'   )  'ON'  'ERROR'
   ;

on_hash_partitioned_table
    : (  'STORE'  'IN'   '(' tablespace ( ',' tablespace )* ')'
  |  '(' 'PARTITION'   partition?  ( 'TABLESPACE'  tablespace )?
    index_compression?  ( 'USABLE'  | 'UNUSABLE'  )?
   ( ',' 'PARTITION'   partition?  ( 'TABLESPACE'  tablespace )?
    index_compression?  ( 'USABLE'  | 'UNUSABLE'  )? )*
    ')'
   )
  ;

on_list_partitioned_table
    : '('  'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?
   ( ',' 'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?
   )*
   ')'
  ;

on_object_clause
  : 'ON'   (  ( schema '.' )? object
   | 'USER'  user ( ',' user )*
   | 'DIRECTORY'  directory_name
   | 'EDITION'  edition_name
   | 'MINING'  'MODEL'  ( schema '.' )? mining_model_name
   | 'JAVA'   (  'SOURCE'  | 'RESOURCE'   ) ( schema '.' )? object
   | 'SQL'  'TRANSLATION'  'PROFILE'  ( schema '.' )? profile
    )
  ;

on_range_partitioned_table
    : '('  'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?
   ( ',' 'PARTITION'
     partition?
   (  (  segment_attributes_clause
   | index_compression
    )+
   )? ( 'USABLE'  | 'UNUSABLE'  )?
   )*
   ')'
  ;

open_keystore
  : 'SET'  'KEYSTORE'  'OPEN'
    ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'CONTAINER'  '='  (  'ALL'  | 'CURRENT'   ) )?
  ;

operation
    : add_set_op
   | append_op
   | case_op
   | copy_op
   | insert_op
   | intersect_op
   | keep_op
   | merge_op
   | minus_op
   | nested_path_op
   | prepend_op
   | remove_op
   | remove_set_op
   | rename_op
   | replace_op
   | set_op
   | sort_op
   | union_op
  ;

option_values
    : (  ( 'VALUE'  '='  '('  'option_value' ( ',' 'option_value' )*  ')'  )
   |
   ( 'MINVALUE'  '=' 'option_value' )
   |
   ( 'MAXVALUE'  '=' 'option_value' )
   )+
  ;

order_by_clause
  : 'ORDER'   'SIBLINGS'?   'BY'
    (  expr | position | c_alias  )
  ( 'ASC'  | 'DESC'  )?
  ( 'NULLS'  'FIRST'  | 'NULLS'  'LAST'  )?
   ( ','  (  expr | position | c_alias  )
   ( 'ASC'  | 'DESC'  )?
   ( 'NULLS'  'FIRST'  | 'NULLS'  'LAST'  )?
   )*
  ;

ordinality_column
  : column_name 'FOR'  'ORDINALITY'
   ;

out_of_line_constraint
    : ( 'CONSTRAINT'  constraint_name )?
   (  'UNIQUE'   '(' column ( ',' column )* ')'
  | 'PRIMARY'  'KEY'   '(' column ( ',' column )* ')'
  | 'FOREIGN'  'KEY'   '(' column ( ',' column )* ')'  references_clause  )
    constraint_state?
  | 'CHECK'   '(' condition ')'   constraint_state?   precheck_state?
  ;

out_of_line_part_storage
  : 'PARTITION'  partition
    (  nested_table_col_properties | LOB_storage_clause | varray_col_properties  )
   ( nested_table_col_properties | LOB_storage_clause | varray_col_properties )*
  (  '('  'SUBPARTITION'  subpartition
    (  nested_table_col_properties | LOB_storage_clause | varray_col_properties  )
   ( nested_table_col_properties | LOB_storage_clause | varray_col_properties
   )*
   ( ',' 'SUBPARTITION'  subpartition
    (  nested_table_col_properties | LOB_storage_clause | varray_col_properties  )
   ( nested_table_col_properties | LOB_storage_clause | varray_col_properties
   )*
   )*
    ')'
  )?
  ;

out_of_line_ref_constraint
    : (  'SCOPE'  'FOR'   '('  (  ref_col | ref_attr  ) ')'
   'IS'  ( schema '.' )? scope_table
  | 'REF'   '('  (  ref_col | ref_attr  ) ')'  'WITH'  'ROWID'
   | ( 'CONSTRAINT'  constraint_name )? 'FOREIGN'  'KEY'
     '('   (  ref_col ( ',' ref_col )? | ref_attr ( ',' ref_attr )?  )  ')'  references_clause
    constraint_state?
   )
  ;

outer_join_clause
     : query_partition_clause?   'NATURAL'? 
  outer_join_type 'JOIN'  table_reference
    query_partition_clause?
   ( 'ON'  condition
   | 'USING'   '('  column ( ',' column )* ')'
   )?
  ;

outer_join_type
    : (  'FULL'  | 'LEFT'  | 'RIGHT'   )  'OUTER'? 
  ;

parallel_clause
    : (  'NOPARALLEL'  | 'PARALLEL'   integer?   )
  ;

parallel_pdb_creation_clause
  : 'PARALLEL'   integer?
  ;

parenthesized_path_pattern_expression
    : '('  path_pattern_expression  parenthesized_path_pattern_where_clause?   ')'
  ;

parenthesized_path_pattern_where_clause
  : 'WHERE'  search_condition
  ;

partial_database_recovery
    : (  'TABLESPACE'  tablespace ( ',' tablespace )*
  | 'DATAFILE'   (  'filename' | filenumber  )
   ( ',' 'filename' | filenumber )*
   )
  ;

partial_index_clause
  : 'INDEXING'   (  'PARTIAL'  | 'FULL'   )
  ;

partition_attributes
  : (  (  physical_attributes_clause
   | logging_clause
   | allocate_extent_clause
   | deallocate_unused_clause
   | shrink_clause
    )+
  )?
  ( 'OVERFLOW'
     (  physical_attributes_clause
   | logging_clause
   | allocate_extent_clause
   | deallocate_unused_clause
    )+
  )?
   table_compression?
   inmemory_clause?
  (  (   (  'LOB'  LOB_item | 'VARRAY'  varray  )  '(' modify_LOB_parameters ')'   ))*
  ;

partition_extended_name
  : 'PARTITION'  partition
  |
  'PARTITION'  'FOR'   '('  partition_key_value ( ',' partition_key_value)*  ')'
  ;

partition_extended_names
    : (  'PARTITION'  | 'PARTITIONS'   )
  partition |  (  'FOR'   '('  partition_key_value ( ',' partition_key_value )*  ')'   )
   ( ',' partition |  (  'FOR'   '('  partition_key_value ( ',' partition_key_value )*  ')'   ) )*
  ;

partition_extension_clause
    : (  'PARTITION'   '(' partition ')'
  | 'PARTITION'  'FOR'   '(' partition_key_value ( ',' partition_key_value)* ')'
  | 'SUBPARTITION'   '(' subpartition ')'
  | 'SUBPARTITION'  'FOR'   '(' subpartition_key_value ( ',' subpartition_key_value)* ')'
   )
  ;

partition_or_key_value
  : partition
  |
  'FOR'   '('  partition_key_value ( ',' partition_key_value )*  ')'
  ;

partition_spec
  : 'PARTITION'   partition?   table_partition_description?
  ;

partitioning_storage_clause
  : ( ( ( 'TABLESPACE'  tablespace | 'TABLESPACE'  'SET'  tablespace_set )
   | 'OVERFLOW'  ( 'TABLESPACE'  tablespace)? | 'TABLESPACE'  'SET'  tablespace_set )?
   | table_compression
   | index_compression
   | inmemory_clause
   | ilm_clause
   | LOB_partitioning_storage
   | 'VARRAY'  varray_item 'STORE'  'AS'  ( 'SECUREFILE'  | 'BASICFILE') ? 'LOB'  LOB_segname
   | json_storage_clause
   )+
  )?
  ;

partitionset_clauses
    : (  range_partitionset_clause | list_partitionset_clause  )
  ;

password_parameters
    : (   (  'FAILED_LOGIN_ATTEMPTS'
    | 'PASSWORD_LIFE_TIME'
    | 'PASSWORD_REUSE_TIME'
    | 'PASSWORD_REUSE_MAX'
    | 'PASSWORD_LOCK_TIME'
    | 'PASSWORD_GRACE_TIME'
    | 'INACTIVE_ACCOUNT_TIME'
     )
    (  expr | 'UNLIMITED'  | 'DEFAULT'   )
   | 'PASSWORD_VERIFY_FUNCTION'   (  function | 'NULL'  | 'DEFAULT'   )
   | 'PASSWORD_ROLLOVER_TIME'   (  expr | 'DEFAULT'   )
   )
  ;

patch_common
  : target_expr  json_query_returning_clause?   pretty?
    'ASCII'?    'TRUNCATE'?    json_query_on_error_clause?
  ;

path_concatenation
    : path_term path_factor
  ;

path_factor
    : (  path_primary | quantifier_path_primary  )
  ;

path_pattern
    : path_variable_declaration?  path_pattern_expression
  ;

path_pattern_expression
  : path_term
  ;

path_pattern_list
  : path_pattern ( ',' path_pattern )*
  ;

path_prefix_clause
  : 'PATH_PREFIX'  '='  (  'path_name' | directory_object_name | 'NONE'   )
  ;

path_primary
    :   element_pattern | parenthesized_path_pattern_expression
  ;

path_term
    :   path_factor | path_concatenation
  ;

path_variable_declaration
    : path_variable
  ;

path_variable
    : identifier
  ;

pdb_change_state
    : pdb_name?   (  pdb_open | pdb_close | pdb_save_or_discard_state  )
  ;

pdb_change_state_from_root
    : (  pdb_name ( ',' pdb_name )* | 'ALL'  ( 'EXCEPT'  pdb_name ( ',' pdb_name )* )?  )
   (  pdb_open | pdb_close | pdb_save_or_discard_state  )
  ;

pdb_close
  : 'CLOSE'   'IMMEDIATE'?   ( instances_clause | relocate_clause )?
  ;

pdb_datafile_clause
    : pdb_name?  'DATAFILE'
     (   (   (  'filename' | filenumber  ) ( ',' 'filename' | filenumber )*  ) | 'ALL'   )
    (  'ONLINE'  | 'OFFLINE'   )
  ;

pdb_dba_roles
  : 'ROLES'  '='  '('  role ( ',' role )*  ')'
  ;

pdb_force_logging_clause
    : (  'ENABLE'  | 'DISABLE'   ) 'FORCE'   (  'LOGGING'  | 'NOLOGGING'   )
  | 'SET'  'STANDBY'  'NOLOGGING'  'FOR'   ( 'DATA'  'AVAILABILITY'  | 'LOAD'  'PERFORMANCE'  )
  ;

pdb_general_recovery
  : 'RECOVER'   'AUTOMATIC'?   ( 'FROM'  'location' )?
   ( 'DATABASE'
    |
   'TABLESPACE'  tablespace ( ',' tablespace )*
   |
   'DATAFILE'   (  'filename' | filenumber  )
   ( ',' 'filename' | filenumber )*
   |
   'LOGFILE'  'filename'
   |
   'CONTINUE'   'DEFAULT'? 
   )?
  ;

pdb_logging_clauses
    : (  logging_clause
  | pdb_force_logging_clause
   )
  ;

pdb_managed_recovery
  : 'RECOVER'  'MANAGED'  'STANDBY'  'DATABASE'   'CANCEL'? 
  ;

pdb_open
  : 'OPEN'
     (  ( 'READ'  'WRITE'  | 'READ'  'ONLY'  | 'HYBRID'  'READ'  'ONLY'  )?  'RESTRICTED'?    'FORCE'? 
   | ( 'READ'  'WRITE'  )? 'UPGRADE'   'RESTRICTED'? 
   | 'RESETLOGS'
     )
    instances_clause?   services_clause?
  ;

pdb_recovery_clauses
    : pdb_name?   (  pdb_general_recovery
   |  (  'BEGIN'  | 'END'   ) 'BACKUP'
    |  (  'ENABLE'  | 'DISABLE'   ) 'RECOVERY'
     )
  ;

pdb_refresh_mode_clause
  : 'REFRESH'  'MODE'   (  'MANUAL'  | 'EVERY'  refresh_interval  (  'MINUTES'  | 'HOURS'  ) | 'NONE'   )
  ;

pdb_save_or_discard_state
    : (  'SAVE'  | 'DISCARD'   ) 'STATE'   instances_clause?
  ;

pdb_settings_clauses
    : (   pdb_name?
    (  'DEFAULT'  'EDITION'  '=' edition_name
   | 'SET'  'DEFAULT'   '('  'BIGFILE'  | 'SMALLFILE'   ')'  'TABLESPACE'
    | 'DEFAULT'  'TABLESPACE'  tablespace_name
   | 'DEFAULT'  'TEMPORARY'  'TABLESPACE'   (  tablespace | tablespace_group_name  )
   | 'RENAME'  'GLOBAL_NAME'  'TO'  database'.' domain ( . domain )*
   | set_time_zone_clause
   | database_file_clauses
   | supplemental_db_logging
   | pdb_storage_clause
   | pdb_logging_clauses
   | pdb_refresh_mode_clause
   | 'REFRESH'   pdb_refresh_switchover_clause?
   | 'PRIORITY'  value  'NONE'? 
   | 'SET'  'CONTAINER_MAP'  '=' 'map_object'
    )
   )
  | 'CONTAINERS'   (  'DEFAULT'  'TARGET'  '='  (   '(' container_name ')'  | 'NONE'
    | 'HOST'  '='  quoted_name
   | 'PORT'  '=' quoted_name  )
    )
  ;

pdb_storage_clause
  : 'STORAGE'
     (   '('   (  'MAXSIZE'  ( 'UNLIMITED'  | size_clause )
   |
   'MAX_AUDIT_SIZE'  ( 'UNLIMITED'  | size_clause )
   |
   'MAX_DIAG_SIZE'  ( 'UNLIMITED'  | size_clause )
    )+
    ')'
   |
   'UNLIMITED'
     )
  ;

pdb_snapshot_clause
  : 'ENABLE'  'SNAPSHOT'   (  'MANUAL'  | 'EVERY'  snapshot_interval  (  'HOURS'  | 'MINUTES'   ) | 'NONE'  )
  ;

pdb_unplug_clause
  : pdb_name 'UNPLUG'  'INTO'  'filename'
  ;

period_definition
  : 'PERIOD'  'FOR'  valid_time_column (  '('  start_time_column',' end_time_column  ')'  )?
  ;

permanent_tablespace_attrs
    : (  'MINIMUM'  'EXTENT'  size_clause
  | 'BLOCKSIZE'  integer  'K'? 
  | logging_clause
  | 'FORCE'  'LOGGING'
   | tablespace_encryption_clause
  | default_tablespace_params
  |  'ONLINE'  | 'OFFLINE'
   | extent_management_clause
  | segment_management_clause
  | flashback_mode_clause
  | lost_write_protection
   )+
  ;

permanent_tablespace_clause
  : 'TABLESPACE'  ( 'IF'  'NOT'  'EXISTS'  )? tablespace
   ( 'DATAFILE'  file_specification ( ',' file_specification )* )?
    permanent_tablespace_attrs?
  ;

physical_attributes_clause
  : (  (  'PCTFREE'  integer
   | 'PCTUSED'  integer
   | 'INITRANS'  integer
   | storage_clause
    )+
  )?
  ;

physical_properties
    : (   deferred_segment_creation?  segment_attributes_clause  table_compression?
    inmemory_table_clause?   ilm_clause?
  |  deferred_segment_creation?  'ORGANIZATION'
     (  'HEAP'   segment_attributes_clause?  heap_org_table_clause
   | 'INDEX'   segment_attributes_clause?  index_org_table_clause
   | 'EXTERNAL'  'PARTITION'  'ATTRIBUTES'  external_table_clause ( 'REJECT'  'LIMIT'  )?
    )
  | 'CLUSTER'  cluster  '(' column ( ',' column )* ')'
   )
  ;

pivot_clause
  : 'PIVOT'   'XML'? 
    '('  aggregate_function  '('  expr  ')'  ( ( 'AS') ? alias )?
   ( ',' aggregate_function  '('  expr  ')'  ( ( 'AS') ? alias )? )*
  ;


pivot_for_clause
  : 'FOR'   (  column
   |  '('  column ( ',' column)*  ')'
    )
  ;

pivot_in_clause
  : 'IN'   '('  ( ( ( expr
     |  '('  expr ( ',' expr)*  ')'
     ) ( ( 'AS') ? alias)?
     )+
     | subquery
     | 'ANY'  ( ',' 'ANY') *
     )
      ')'
  ;

plsql_declarations
  : ( function_declaration | procedure_declaration )+
  ;

policy_clause
     : '('  ( 'OPTIMIZE'  condition_clause )? | tiering_clause  PLSQL_function_name?   ')'
  ;

pos_member_keys
  : '( ' member_key_expr ( ',' member_key_expr)*')? '
  ;

preceding_boundary
    : (  'UNBOUNDED'  'PRECEDING'  | offset_expr 'PRECEDING'   )
  'AND'
    (  'CURRENT'  'MEMBER'
    | offset_expr  (  'PRECEDING'  | 'FOLLOWING'   )
   | 'UNBOUNDED'  'FOLLOWING'
    )
  ;

prefix_compression
  : 'COMPRESS'   integer?  | 'NOCOMPRESS'
   ;

prepare_clause
    : 'PREPARE'  'MIRROR'  'COPY'  copy_name
   ( 'WITH'   (  'EXTERNAL'  | 'NORMAL'  | 'HIGH'   ) 'REDUNDANCY'  )?
   ( 'FOR'  'DATABASE'  target_cdb_name )?
  ;

prepend_op
  : 'PREPEND'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'REPLACE'  | 'CREATE'   ) 'ON'  'MISMATCH'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'EMPTY'  )?
  ;

privilege_audit_clause
  : 'PRIVILEGES'  system_privilege ( ',' system_privilege )*
  ;

program_unit
    : (  'FUNCTION'  ( schema '.' )? function_name
  |
  'PROCEDURE'  ( schema '.' )? procedure_name
  |
  'PACKAGE'  ( schema '.' )? package_name  )
  ;

property_clause
  : 'PROPERTY'   (  'SET'  | 'REMOVE'   ) 'DEFAULT_CREDENTIAL'  '=' SYSTEM.'OPCTEST'
   ;

property_exists
  : 'PROPERTY_EXISTS'   '('  element_reference ',' property_name  ')'
  ;

proxy_clause
    : (  'GRANT'  'CONNECT'  'THROUGH'   (  'ENTERPRISE'  'USERS'  | db_user_proxy db_user_proxy_clauses  )
  | 'REVOKE'  'CONNECT'  'THROUGH'   (  'ENTERPRISE'  'USERS'  | db_user_proxy  ) )
  ;

qdr_expression
  : 'QUALIFY'   '('  calc_meas_expression',' qualifier  ')'
  ;

qualified_disk_clause
  : search_string
  ( 'NAME'  disk_name )?
  ( 'SIZE'  size_clause )?
  ( 'FORCE'  | 'NOFORCE'  )?
  ;

qualified_template_clause
  : 'ATTRIBUTE'
    '('  redundancy_clause
   striping_clause
   ')'
  ;

qualifier
  : hierarchy_ref '=' member_expression
  ;

quantifier_path_primary
    : (  path_primary | graph_pattern_quantifier  )
  ;

query_block
    : with_clause?
  'SELECT'   hint?  (  (   (  'DISTINCT'  | 'UNIQUE'   ) | 'ALL'   ) )? select_list
   ( 'FROM'   (  table_reference | join_clause |  '('  join_clause  ')'  | inline_analytic_view  ) )*
    where_clause?
    hierarchical_query_clause?
    group_by_clause?
   ( model_clause | window_clause )?
  ;

query_object_field_name
    : object_field_name
  ;

query_partition_clause
  : 'PARTITION'  'BY'
     (  expr( ',' expr )*
   |  '('  expr( ',' expr )*  ')'
    )
  ;

query_rewrite_clause
    : (  'ENABLE'  | 'DISABLE'   ) 'QUERY'  'REWRITE'   unusable_editions_clause?
  ;

query_scalar_field_name
     : (  name | quoted_name  )
  ;

query_table_expression
    : (  query_name
  | ( schema '.' )?
    (  table ( modified_external_table
   | partition_extension_clause
   |  '@'  dblink
   )?
   |  (  view | materialized view  ) (  '@'  dblink )?
   | hierarchy
   | analytic_view ( 'HIERARCHIES'
     '('  ( ( attr_dim. )? hierarchy ( ',' ( attr_dim. )? hierarchy )* )?  ')'  )?
   | inline_external_table
    ) sample_clause?
  |  'LATERAL'?    '(' subquery  subquery_restriction_clause?  ')'
  | table_collection_expression
   )
  ;

quiesce_clauses
  : 'QUIESCE'  'RESTRICTED'  | 'UNQUIESCE'
   ;

quotagroup_clauses
    : (  'ADD'  'QUOTAGROUP'  quotagroup_name ( 'SET'  property_name '=' property_value )?
  | 'MODIFY'  'QUOTAGROUP'  quotagroup_name 'SET'  property_name '=' property_value
  | 'MOVE'  'FILEGROUP'  filegroup_name 'TO'  quotagroup_name
  | 'DROP'  'QUOTAGROUP'  quotagroup_name
   )
  ;

qry_transform_clause
  : 'ENABLE'  'QUERY'  'TRANSFORM'  ( 'RELY'  | 'NORELY'  )?
  ;

range_partition_desc
  : 'PARTITION'  partition?
  range_values_clause
  table_partition_description
  (  '('   (  range_subpartition_desc ( ',' range_subpartition_desc)*
   | list_subpartition_desc ( ',' list_subpartition_desc)*
   | individual_hash_subparts ( ',' individual_hash_subparts)*
    )
    ')'  | hash_subparts_by_quantity )?
  ;

range_partitions
  : 'PARTITION'  'BY'  'RANGE'   '(' column( ',' column )* ')'
   ( 'INTERVAL'   '(' expr ')'  ( 'STORE'  'IN'   '('  tablespace ( ',' tablespace)* ')'  )? )?
   '('  'PARTITION'   partition?
   range_values_clause table_partition_description
    external_part_subpart_data_props?
   ( ',' 'PARTITION'   partition?
   range_values_clause table_partition_description
    external_part_subpart_data_props?
   )*
   ')'
  ;

range_partitionset_clause
  : 'PARTITIONSET'  'BY'  'RANGE'   '(' column ( ',' column)* ')'
   'PARTITION'  'BY'  'CONSISTENT'  'HASH'   '(' column ( ',' column)* ')'
   ( 'SUBPARTITION'  'BY'   (   (  'RANGE'  | 'HASH'   )  '(' column ( ',' column)* ')'
   | 'LIST'   '(' column ')'
    )
    subpartition_template?
   )?
   'PARTITIONS'  'AUTO'   '('  range_partitionset_desc ( ',' range_partitionset_desc)*  ')'
  ;

range_partitionset_desc
  : 'PARTITIONSET'  partition_set range_values_clause
   ( 'TABLESPACE'  'SET'  tablespace_set )?
    LOB_storage_clause?
   ( 'SUBPARTITIONS'  'STORE'  'IN'   '('  tablespace_set …  ')'  )?
  ;

range_subpartition_desc
  : 'SUBPARTITION'  subpartition? range_values_clause
   read_only_clause? indexing_clause? partitioning_storage_clause?
   external_part_subpart_data_props?
  ;

range_values_clause
  : 'VALUES'  'LESS'  'THAN'
     '('  (  literal | 'MAXVALUE'   )
   ( ','  (  literal | 'MAXVALUE'   ) )*
    ')'
  ;

read_only_clause
    : (  'READ'  'ONLY'   ) |  (  'READ'  'WRITE'   )
  ;

rebalance_diskgroup_clause
  : 'REBALANCE'
    (  (  (  (  'WITH'  | 'WITHOUT'   ) phase ( ',' phase)* )? ( 'POWER'  integer )? ( 'WAIT'  | 'NOWAIT'  )?  )
   |
    (  'MODIFY'  'POWER'   integer?   )
   )?
  ;

rebuild_clause
  : 'REBUILD'
    (  (  'PARTITION'  partition
   | 'SUBPARTITION'  subpartition
    )
   |  (  'REVERSE'  | 'NOREVERSE'   )
   )?
   ( parallel_clause
   | 'TABLESPACE'  tablespace
   | 'PARAMETERS'   '('  'ODCI_parameters'  ')'
   | XMLIndex_parameters_clause
   | 'ONLINE'
    | physical_attributes_clause
   | index_compression
   | logging_clause
   | partial_index_clause
   )*
  ;

records_per_block_clause
    : (  'MINIMIZE'  | 'NOMINIMIZE'   ) 'RECORDS_PER_BLOCK'
   ;

recovery_clauses
    : (  general_recovery
  | managed_standby_recovery
  | 'BEGIN'  'BACKUP'
   | 'END'  'BACKUP'
    )
  ;

redo_log_file_spec
  : ( 'filename | ASM_filename'
  |  '(' 'filename | ASM_filename'
   ( ',' 'filename | ASM_filename' )* ')'
  )?
  ( 'SIZE'  size_clause )?
  ( 'BLOCKSIZE'  size_clause
   'REUSE'? 
  ;

redundancy_clause
  : ( 'MIRROR'  | 'HIGH'  | 'UNPROTECTED'  | 'PARITY'  | 'DOUBLE') ?
  ;

reference_model
  : 'REFERENCE'  reference_model_name 'ON'   '(' subquery ')'
   model_column_clauses  cell_reference_options?
  ;

reference_partition_desc
  : 'PARTITION'  partition? table_partition_description?  ')'
  ;

reference_partitioning
  : 'PARTITION'  'BY'  'REFERENCE'   '('  constraint  ')'
   (  '(' reference_partition_desc... ')'  )?
  ;

references_clause
  : 'REFERENCES'  ( schema '.' )? object (  '(' column ( ',' column )* ')'  )?
   ( 'ON'  'DELETE'   (  'CASCADE'  | 'SET'  'NULL'   ) )?
  ;

register_logfile_clause
  : 'REGISTER'  ( 'OR'  'REPLACE'  )?
   ( 'PHYSICAL'  | 'LOGICAL'  )?
  'LOGFILE'  ( file_specification ( ',' file_specification )*
   ( 'FOR'  logminer_session_name )?
  ;

regular_entry
    : 'KEY'?   expr 'VALUE'  expr
   | expr ( ':' expr )?
  ;

relational_properties
    : (  column_definition
  | virtual_column_definition
  | period_definition
  |  (  out_of_line_constraint | out_of_line_ref_constraint  )
  | supplemental_logging_props
   )
   ( ','  (  column_definition
   | virtual_column_definition
   | period_definition
   |  (  out_of_line_constraint | out_of_line_ref_constraint  )
   | supplemental_logging_props
    )
   )*
  ;

relational_table
  : (  '(' relational_properties ')'  )?
   immutable_table_clauses?
   blockchain_table_clauses?
  ( 'DEFAULT'  'COLLATION'  collation_name )?
  ( 'ON'  'COMMIT'   (  'DROP'  | 'PRESERVE'   ) 'DEFINITION'  )?
  ( 'ON'  'COMMIT'   (  'DELETE'  | 'PRESERVE'   ) 'ROWS'  )?
   physical_properties?
   table_properties?
  ;

relocate_clause
  : 'RELOCATE'  ( 'TO'  'instance_name' )?
  | 'NORELOCATE'
   ;

remove_op
  : 'REMOVE'  pathExpr (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'MISSING'  )?
  ;

rename_column_clause
  : 'RENAME'  'COLUMN'  old_name 'TO'  new_name
  ;

rename_disk_clause
  : 'RENAME'
     (  'DISK'  old_disk_name 'TO'  new_disk_name ( ',' old_disk_name 'TO'  new_disk_name )*
   | 'DISKS'  'ALL'   )
  ;

rename_index_partition
  : 'RENAME'
     (  'PARTITION'  partition | 'SUBPARTITION'  subpartition  )
  'TO'  new_name
  ;

rename_lob_storage_clause
  : 'RENAME'  'LOB'  lob_item lob_rename_parameters
  ;

rename_op
  : 'RENAME'  pathExpr 'WITH'  stringLiteral (  (  'IGNORE'  | 'ERROR'   )  ')'  'ON'  'MISSING'  )?
  ;

rename_partition_subpart
  : 'RENAME'   (  partition_extended_name
   | subpartition_extended_name
    ) 'TO'  new_name
  ;

replace_disk_clause
  : 'REPLACE'  'DISK'  disk_name 'WITH'  'path_name' ( 'FORCE'  | 'NOFORCE'  )?
   ( ',' disk_name 'WITH'  'path_name' ( 'FORCE'  | 'NOFORCE'  )? )*
  ( 'POWER'  integer )? ( 'WAIT'  | 'NOWAIT'  )?
  ;

replace_op
  : 'REPLACE'  pathExpr '=' rhsExpr
   (  (  'CREATE'  | 'IGNORE'  | 'ERROR'  ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'REMOVE'  | 'NULL'   ) 'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'EMPTY'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'ERROR'  )?
  ;

resize_disk_clause
  : 'RESIZE'  'ALL'  ( 'SIZE'  size_clause )?
  ;

resource_parameters
    : (   (  'SESSIONS_PER_USER'
    | 'CPU_PER_SESSION'
    | 'CPU_PER_CALL'
    | 'CONNECT_TIME'
    | 'IDLE_TIME'
    | 'LOGICAL_READS_PER_SESSION'
    | 'LOGICAL_READS_PER_CALL'
    | 'COMPOSITE_LIMIT'
     )
    (  integer | 'UNLIMITED'  | 'DEFAULT'   )
  | 'PRIVATE_SGA'
     (  size_clause | 'UNLIMITED'  | 'DEFAULT'   )
   )
  ;

result_cache_clause
  : 'RESULT_CACHE'   '('   '('  '('  ( 'MODE'   ( 'DEFAULT'  | 'FORCE'  ) )? ( ',' 'STANDBY'   ( 'ENABLE'  | 'DISABLE'  ) )?  ')'
   |  '('  ( 'STANDBY'   ( 'ENABLE'  | 'DISABLE'  ) )? ( ',' 'MODE'   ( 'DEFAULT'  | 'FORCE'  ) )?  ')'   ')'   ')'
  ;

return_rows_clause
  : 'RETURN'   (  'UPDATED'  | 'ALL'   ) 'ROWS'
   ;

returning_clause
    : (  'RETURN'  | 'RETURNING'   )  '('  ( 'OLD'  | 'NEW'  )? expr ( ',' ( 'OLD'  | 'NEW'  )? expr )*  ')'
  'INTO'  data_item ( ',' data_item )*
  ;

reverse_migrate_key
  : 'SET'   'ENCRYPTION'?   'KEY'
    'IDENTIFIED'  'BY'  software_keystore_password
   ( 'FORCE'  'KEYSTORE'  )?
   'REVERSE'  'MIGRATE'  'USING'  HSM_auth_string
  ;

revoke_object_privileges
    : (  object_privilege | 'ALL'   'PRIVILEGES'?    )
   ( ','  (  object_privilege | 'ALL'   'PRIVILEGES'?    ) )*
  on_object_clause
  'FROM'  revokee_clause
  ( 'CASCADE'  'CONSTRAINTS'  | 'FORCE'  )?
  ;

revoke_roles_from_programs
    : (  role ( ',' role )* | 'ALL'   ) 'FROM'  program_unit ( ',' program_unit )*
  ;

revoke_system_privileges
    : (  system_privilege | role | 'ALL'  'PRIVILEGES'   )
   ( ','  (  system_privilege | role | 'ALL'  'PRIVILEGES'   ) )*
  'FROM'  revokee_clause
  ;

revokee_clause
    : (  user | role | 'PUBLIC'   )
   ( ','  (  user | role | 'PUBLIC'   ) )*
  ;

rhs_expr
    : (   '(' sql_expr ( 'FORMAT'  'JSON'  )?  ')'  |  '('  'PATH'  path_expr  ')'   )
  ;

role_audit_clause
  : 'ROLES'  role ( ',' role )*
  ;

rolling_migration_clauses
    : (  'START'  'ROLLING'  'MIGRATION'  'TO'  'ASM_version'
  | 'STOP'  'ROLLING'  'MIGRATION'
    )
  ;

rolling_patch_clauses
    : (  'START'  'ROLLING'  'PATCH'
   | 'STOP'  'ROLLING'  'PATCH'
    )
  ;

rollup_cube_clause
    : (  'ROLLUP'  | 'CUBE'   )  '(' grouping_expression_list ')'
  ;

root_query_field
  : root_query_field_name  directives?  selection_set
  ;

root_query_field_name
  : object_type_name_lower
  ;

routine_clause
  : ( schema '.' )? ( type. | package. )?
   (  function | procedure | method  )
  (  '@' dblink_name )?
   '('  ( argument ( ',' argument )* )?  ')'
  ;

row_limiting_clause
  : ( 'OFFSET'  offset  (  'ROW'  | 'ROWS'   ) )?
  ( fetch_clause
   row_limiting_partition_clause
   row_specification
   accuracy_clause
  )?
  ;

row_limiting_partition_clause
  : ( '('  partition_count (  (  'PARTITION'  | 'PARTITIONS'   ) 'BY'  )? partition_by_expr ','  ')' )*
  ;

row_movement_clause
    : (  'ENABLE'  | 'DISABLE'   ) 'ROW'  'MOVEMENT'
   ;

row_pattern
  : ( row_pattern | )? row_pattern_term
  ;

row_pattern_aggregate_func
  : ( 'RUNNING'  | 'FINAL'  )? aggregate_function
  ;

row_pattern_classifier_func
  : 'CLASSIFIER'  '('  ')'
  ;

row_pattern_clause
  : 'MATCH_RECOGNIZE'   '('
    row_pattern_partition_by?
    row_pattern_order_by?
    row_pattern_measures?
    row_pattern_rows_per_match?
    row_pattern_skip_to?
   'PATTERN'   '(' row_pattern ')'
    row_pattern_subset_clause?
   'DEFINE'  row_pattern_definition_list
    ')'
  ;

row_pattern_definition
  : variable_name 'AS'  condition
  ;

row_pattern_definition_list
  : row_pattern_definition ( ',' row_pattern_definition )*
  ;

row_pattern_factor
  : row_pattern_primary  row_pattern_quantifier?
  ;

row_pattern_match_num_func
  : 'MATCH_NUMBER'  '('  ')'
  ;

row_pattern_measure_column
  : expr 'AS'  c_alias
  ;

row_pattern_measures
  : 'MEASURES'  row_pattern_measure_column ( ',' row_pattern_measure_column )*
  ;

row_pattern_nav_compound
    : (  'PREV'  | 'NEXT'   )
   '('  ( 'RUNNING'  | 'FINAL'  )?  (  'FIRST'  | 'LAST'   )  '('  expr ( ',' offset )?  ')'  ( ',' offset)?  ')'
  ;

row_pattern_nav_logical
  : ( 'RUNNING'  | 'FINAL'  )?  (  'FIRST'  | 'LAST'   )  '('  expr ( ',' offset )?  ')'
  ;

row_pattern_nav_physical
    : (  'PREV'  | 'NEXT'   )  '('  expr ( ',' offset )?  ')'
  ;

row_pattern_navigation_func
  : row_pattern_nav_logical
  | row_pattern_nav_physical
  | row_pattern_nav_compound
  ;

row_pattern_order_by
  : 'ORDER'  'BY'  column ( ',' column )*
  ;

row_pattern_partition_by
  : 'PARTITION'  'BY'  column ( ',' column )*
  ;

row_pattern_permute
  : 'PERMUTE'   '('  row_pattern ( ',' row_pattern )* ')'
  ;

row_pattern_primary
  : variable_name
  | '$'
  | '^'
  |  '('   row_pattern?   ')'
  |  ( - row_pattern - )
  | row_pattern_permute
  ;

row_pattern_quantifier
  : '*' ( '? ' )?
  | '+' ( '? ' )?
  | '? ' ( '? ' )?
  |  (   unsigned_integer?  ','  unsigned_integer?   ) ( '? ' )?
  |  (  unsigned_integer  )
  ;

row_pattern_rec_func
  : row_pattern_classifier_func
  | row_pattern_match_num_func
  | row_pattern_navigation_func
  | row_pattern_aggregate_func
  ;

row_pattern_rows_per_match
  : 'ONE'  'ROW'  'PER'  'MATCH'
   | 'ALL'  'ROWS'  'PER'  'MATCH'
   ;

row_pattern_skip_to
  : 'AFTER'  'MATCH'   (
   'SKIP'  'TO'  'NEXT'  'ROW'
    | 'SKIP'  'PAST'  'LAST'  'ROW'
    | 'SKIP'  'TO'  'FIRST'  variable_name
   | 'SKIP'  'TO'  'LAST'  variable_name
   | 'SKIP'  'TO'  variable_name
    )
  ;

row_pattern_subset_clause
  : 'SUBSET'  row_pattern_subset_item ( ',' row_pattern_subset_item )*
  ;

row_pattern_subset_item
  : variable_name '='  '('  variable_name ( ',' variable_name )?  ')'
  ;

row_pattern_term
    : row_pattern_term?  row_pattern_factor
  ;

row_specification
  : ( rowcount | percent 'PERCENT'  )?  (  'ROW'  | 'ROWS'   )  (  'ONLY'  | 'WITH'  'TIES'   )
  ;

sample_clause
  : 'SAMPLE'   'BLOCK'? 
    '(' sample_percent ')'
   ( 'SEED'   '(' seed_value ')'  )?
  ;

scalar_field_name
    : (  lower_case_name | quoted_name  )
  ;

schema_name_lower
     : (  lower_case_name | quoted_name  )
  ;

scoped_table_ref_constraint
    : (  'SCOPE'  'FOR'   '('  (  ref_column | ref_attribute  ) ')'
   'IS'  ( schema '.' )?  (  scope_table_name | c_alias  )
   )
  ;

scrub_clause
  : 'SCRUB'  ( 'FILE'  'ASM_filename' | 'DISK'  disk_name )?
   ( 'REPAIR'  | 'NOREPAIR'  )?
   ( 'POWER'   (  'AUTO'  | 'LOW'  | 'HIGH'  | 'MAX'   ) )?
   ( 'WAIT'  | 'NOWAIT'  )?
   ( 'FORCE'  | 'NOFORCE'  )?
    'STOP'? 
  ;

search_clause
    : (  'SEARCH'
     (  'DEPTH'  'FIRST'  'BY'  c_alias ( ',' c_alias)*
   ( 'ASC'  | 'DESC'  )?
   ( 'NULLS'  'FIRST'  | 'NULLS'  'LAST'  )?
   | 'BREADTH'  'FIRST'  'BY'  c_alias ( ',' c_alias)*
   ( 'ASC'  | 'DESC'  )?
   ( 'NULLS'  'FIRST'  | 'NULLS'  'LAST'  )?
    )
   'SET'  ordering_column
   )
  ;

searched_case_expression
  : ( 'WHEN'  condition 'THEN'  return_expr )+
  ;

secret_management_clauses
    : (  add_update_secret
  | delete_secret
  | add_update_secret_seps
  | delete_secret_seps
   )
  ;

security_clause
  : 'GUARD'   (  'ALL'  | 'STANDBY'  | 'NONE'   )
  ;

security_clauses
    : (   (  'ENABLE'  | 'DISABLE'   ) 'RESTRICTED'  'SESSION'
    | 'SET'  'ENCRYPTION'  'WALLET'  'OPEN'
    'IDENTIFIED'  'BY'   (  quoted_name | quoted_name  )
   | 'SET'  'ENCRYPTION'  'WALLET'  'CLOSE'
    ( 'IDENTIFIED'  'BY'   (  quoted_name | quoted_name  ) )?
   | set_encryption_key
   )
  ;

segment_attributes_clause
    : (  physical_attributes_clause
  | ( 'TABLESPACE'  tablespace | 'TABLESPACE'  'SET'  tablespace_set )
  | logging_clause
   )+
  ;

segment_management_clause
  : 'SEGMENT'  'SPACE'  'MANAGEMENT'   (  'AUTO'  | 'MANUAL'   )
  ;

self_clause
    : (  'INCLUDE'  | 'EXCLUDE'   ) 'SELF'
   ;

select_list
    : (  *
  |  (  query_name.*
   | ( schema '.' )?  (  table | view | materialized view  ) .*
   | t_alias.*
   | expr (  'AS'?   c_alias )?
    )
   ( ','  (  query_name.*
   | ( schema '.' )?  (  table | view | materialized view  ) .*
   | t_alias.*
   | expr (  'AS'?   c_alias )?
    )
   )*
   )
  ;

selection
    : (  field | fragment_spread  )
  ;

selection_list
  : selection+
  ;

selection_set
    : '('  (  (  selection_list  ) )?  ')'  |  '('   (  selection_list  )  ')'
  ;

service_name_convert
  : 'SERVICE_NAME_CONVERT'  '='     (   '('  'service_name'',' 'replacement_service_name'
   ( ',' 'service_name'',' 'replacement_service_name' )*  ')'
   |
   'NONE'
     )
  ;

services_clause
  : 'SERVICES'  '='  (   '('  'service_name' ( ',' 'service_name' )*  ')'
   | 'ALL'  ( 'EXCEPT'   '('  'service_name' ( ',' 'service_name' )*  ')'  )?  )
  ;

set_encryption_key
    : (  'SET'  'ENCRYPTION'  'KEY'
    'IDENTIFIED'  'BY'
     (
   quoted_name
    (  'WITH'  'BACKUP'  'USING'  backup_identifier
   | 'REVERSE'  'MIGRATE'  'USING'  quoted_name 'WITH'  'BACKUP'
    ( 'USING'  backup_identifier )?
    )
   | quoted_name 'MIGRATE'  'USING'  quoted_name
    )
   )
  ;

set_key
  : 'SET'   'ENCRYPTION'?   'KEY'   (  mkid ':' mk | mk  )
   ( 'USING'  'TAG'  'tag' )?
   ( 'USING'  'ALGORITHM'  'encrypt_algorithm' )?
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
   ( 'CONTAINER'  '='  (  'ALL'  | 'CURRENT'   ) )?
  ;

set_key_tag
  : 'SET'  'TAG'  'tag' 'FOR'  'key_id'
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

set_op
  : 'SET'  pathExpr '=' rhsExpr
   (  ( 'IGNORE'  | 'ERROR'  | 'REPLACE'  ) 'ON'  'EXISTING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'REMOVE'  | 'NULL'   ) 'ON'  'NULL'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'EMPTY'  )?
   (  (  'IGNORE'  | 'ERROR'  ) 'ON'  'ERROR'  )?
  ;

set_parameter_clause
  : parameter_name '='    parameter_value ( ',' parameter_value )*
   ( 'COMMENT'  '=' string )?
    'DEFERRED'? 
   ( 'CONTAINER'  '=' ( 'CURRENT'  | 'ALL'  ) )?
   (  (  'SCOPE'  '=' ( 'MEMORY'  | 'SPFILE'  | 'BOTH'  )
   | 'SID'  '=' ( 'sid' | '*' )
    )+
   )?
  ;

set_to_set_function
  : hier_union | hier_union_all | hier_intersect |
   hier_minus | hier_distinct | hier_range
   | hier_window | hier_expand
  ;

set_subpartition_template
  : 'SET'  'SUBPARTITION'  'TEMPLATE'
     (   '('  range_subpartition_desc ( ',' range_subpartition_desc)*  ')'
   |  '('  list_subpartition_desc ( ',' list_subpartition_desc)*  ')'
   |  '('  individual_hash_subparts ( ',' individual_hash_subparts)*  ')'
   |  '('  ')'
   | hash_subpartition_quantity
    )
  ;

set_time_zone_clause
  : 'SET'  'TIME_ZONE'  '='    ' (   (  '+' | '-'  ) hh ':' mi | time_zone_region  )'
  ;

shards_clause
  : 'SHARDS'   '('  ( schema '.')?  (  table | view  )  ')'
  ;

share_clause
  : 'HIERARCHY'  hierarchy_ref
    (  'PARENT'
    | 'LEVEL'  level_ref
   | 'MEMBER'  member_expression
    )
  ;

share_of_expression
  : 'SHARE_OF'   '('  calc_meas_expression share_clause  ')'
  ;

sharing_clause
  : 'SHARING'  '='  (  'METADATA'  | 'DATA'  | 'NONE'   )
  ;

shrink_clause
  : 'SHRINK'  'SPACE'   'COMPACT'?    'CASCADE'? 
  ;

shutdown_dispatcher_clause
  : 'SHUTDOWN'   'IMMEDIATE'?   dispatcher_name
  ;

simple_case_expression
  : expr
   ( 'WHEN'  comparison_expr 'THEN'  return_expr )+
  ;

simple_expression
    : (  ( query_name.
   | ( schema '.')?  (  table '.' | view '.' | materialized view '.'  )
   | t_alias.
   )?  (  column | 'ROWID'   )
  | 'ROWNUM'
   | string
  | number
  | sequence.  (  'CURRVAL'  | 'NEXTVAL'   )
  | 'NULL'
   | 'TRUE'
   | 'FALSE'
    )
  ;

simple_object_type_name_lower
     : (  lower_case_name | quoted_name  )
  ;

single_column_for_loop
  : 'FOR'  dimension_column
    (  'IN'   '('   (  literal ( ',' literal )*
   | subquery
    )
    ')'
   | ( 'LIKE'  pattern )? 'FROM'  literal 'TO'  literal
    (  'INCREMENT'  | 'DECREMENT'   ) literal
    )
  ;

single_table_insert
  : insert_into_clause
   (   (  insert_values_clause | insert_set_clause  ) returning_clause?
  |  by_name_position?  subquery
   )  error_logging_clause?
  ;

size_clause
  : integer ( 'K'  | 'M'  | 'G'  | 'T'  | 'P'  | 'E'  )?
  ;

sort_op
  : 'SORT'  path_expr
    '('  'REVERSE'
    |  '('  ( 'REMOVE'  'NULLS'  )? 'ORDER'  'BY'   '('  path_expr ( 'ASC'  | 'DESC'  )?  ')'
   ( ','  '('  path_expr ( 'ASC'  | 'DESC'  )?  ')'  )*
   | ( 'ASC'  | 'DESC'  )?  'UNIQUE'?   ( 'REMOVE'  'NULLS'  )?
    ')'
    ')'
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'MISMATCH'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'EMPTY'  )?
   (  (  'IGNORE'  | 'ERROR'   ) 'ON'  'ERROR'  )?
  ;

source_clause
  : ( schema '.' )? fact_table_or_view  'REMOTE'?    '('  (  'AS'?   alias )?  ')'
  ;

source_file_directory
  : 'SOURCE_FILE_DIRECTORY'  '='  (  'directory_path_name' | 'NONE'   )
  ;

source_file_name_convert
  : 'SOURCE_FILE_NAME_CONVERT'  '='     (   '('  'filename_pattern'',' 'replacement_filename_pattern'
   ( ',' 'filename_pattern'',' 'replacement_filename_pattern' )*  ')'
   |
   'NONE'
     )
  ;

source_predicate
  : vertex_reference 'IS'  ( 'NOT') ? 'SOURCE'  'OF'  edge_reference
  ;

split_index_partition
  : 'SPLIT'  'PARTITION'  partition_name_old
   'AT'   '(' literal ( ',' literal )* ')'
   ( 'INTO'   '(' index_partition_description','
   index_partition_description
    ')'
   )?
    parallel_clause?
  ;

split_nested_table_part
  : 'NESTED'  'TABLE'  column 'INTO'
     '('  nested_table_partition_spec',' nested_table_partition_spec
   split_nested_table_part?
    ')'  split_nested_table_part?
  ;

split_partitionset
  : 'SPLIT'  'PARTITIONSET'  quoted_name
   'INTO'
     (  range_partitionset_clause | list_partitionset_clause  ) ','
   'PARTITIONSET'  partition_set
   ( 'TABLESPACE'  'SET'  tablespace_set")?
   ( 'LOB'   '('  '(' lob_column_name ')' ( ',' lob_column_name)* ')'  'STORE'  'AS'
     '('  'TABLESPACE'  'SET'   '('   '(' tablespace_set ')' ( ',' tablespace_set)*  ')'  )?
   ( 'SUBPARTITIONS'  'STORE'  'IN'   '('   '(' tablespace_set ')' ( ',' tablespace_set)*  ')'  )?
  ;

split_table_partition
  : 'SPLIT'  partition_extended_name
    (  'AT'   '(' literal ( ',' literal)*  ')'
   ( 'INTO'   '('  range_partition_desc',' range_partition_desc  ')'  )?
   | 'VALUES'   '('  list_values  ')'
   ( 'INTO'   '('  list_partition_desc',' list_partition_desc  ')'  )?
   | 'INTO'   '('   (  range_partition_desc ( ',' range_partition_desc )*
   | list_partition_desc ( ',' list_partition_desc )*  )
   ',' partition_spec  ')'
    )  split_nested_table_part?
    filter_condition?
    dependent_tables_clause?
    update_index_clauses?
    parallel_clause?
    allow_disallow_clustering?
    'ONLINE'? 
  ;

split_table_subpartition
  : 'SPLIT'  subpartition_extended_name
    (  'AT'   '('  literal ( ',' literal)*  ')'
   ( 'INTO'   '('  range_subpartition_desc',' range_subpartition_desc  ')'  )?
   | 'VALUES'   '('  list_values  ')'
   ( 'INTO'   '('  list_subpartition_desc',' list_subpartition_desc  ')'  )?
   | 'INTO'   '('   (  range_subpartition_desc ( ',' range_subpartition_desc )*
   | list_subpartition_desc ( ',' list_subpartition_desc )*  )
   ',' subpartition_spec  ')'
    )  filter_condition?
    dependent_tables_clause?
    update_index_clauses?
    parallel_clause?
    allow_disallow_clustering?
    'ONLINE'? 
  ;

sql_format
  : ( '+' | '-')? days hours ':' minutes ':' seconds ( . frac_secs )?
  ;

standard_actions
  : 'ACTIONS'
     (   (  object_action | 'ALL'   ) (  '('  column ( ',' column  ')' )*
   'ON'   (  'DIRECTORY'  directory_name
   | 'MINING'  'MODEL'  ( schema '.' )? object_name
   | ( schema '.' )? object_name  )
   |  (  system_action | 'ALL'   )
    )
   (  (  object_action | 'ALL'   )
   'ON'   (  'DIRECTORY'  directory_name
   | 'MINING'  'MODEL'  ( schema '.' )? object_name
   | ( schema '.' )? object_name  )
   |  (  system_action | 'ALL'   ) )*
  ;

standby_database_clauses
    : (   (  activate_standby_db_clause
  | maximize_standby_db_clause
  | register_logfile_clause
  | commit_switchover_clause
  | start_standby_clause
  | stop_standby_clause
  | convert_database_clause
   )  parallel_clause?   )
  |
   (  switchover_clause | failover_clause  )
  ;

standbys_clause
  : 'STANDBYS'  '='  (   '('  'cdb_name' ( ',' 'cdb_name' )*  ')'
   |  (  'ALL'  ( 'EXCEPT'   '('  'cdb_name' ( ',' 'cdb_name' )*  ')'  )?  )
   | 'NONE'
     )
  ;

start_standby_clause
  : 'START'  'LOGICAL'  'STANDBY'  'APPLY'
    'IMMEDIATE'? 
   'NODELAY'? 
  ( 'NEW'  'PRIMARY'  dblink
  | 'INITIAL'   scn_value?
  |  (  'SKIP'  'FAILED'  'TRANSACTION'  | 'FINISH'   )
  )?
  ;

startup_clauses
    : (  'MOUNT'  (  (  'STANDBY'  | 'CLONE'   ) 'DATABASE'  )?
  | 'OPEN'
     (  ( 'READ'  'WRITE'  )?
   ( 'RESETLOGS'  | 'NORESETLOGS'  )?
   ( 'UPGRADE'  | 'DOWNGRADE'  )?
   | 'READ'  'ONLY'
     )
   )
  ;

statement_clauses
  : 'CLAUSE'
    (   (  '='  '('  'clause' ( ',' 'clause' )*  ')'   )
  |  (  '='  '('  'clause'  ')'  clause_options  )
  |  (  'ALL'  ( 'EXCEPT'  '='  '('  'clause' ( ',' 'clause' )*  ')'  )?  )
   )
  ;

static_base_profile
  : 'FROM'  base_profile
  ;

still_image_object_types
    : (  SI_StillImage
  | SI_AverageColor
  | SI_PositionalColor
  | SI_ColorHistogram
  | SI_Texture
  | SI_FeatureList
  | SI_Color
   )
  ;

stop_standby_clause
    : (  'STOP'  | 'ABORT'   ) 'LOGICAL'  'STANDBY'  'APPLY'
   ;

storage_clause
  : 'STORAGE'
    '('  (  'INITIAL'  size_clause
   | 'NEXT'  size_clause
   | 'MINEXTENTS'  integer
   | 'MAXEXTENTS'  ( integer | 'UNLIMITED'  )
   | maxsize_clause
   | 'PCTINCREASE'  integer
   | 'FREELISTS'  integer
   | 'FREELIST'  'GROUPS'  integer
   | 'OPTIMAL'  ( size_clause | 'NULL'  )?
   | 'BUFFER_POOL'  ( 'KEEP'  | 'RECYCLE'  | 'DEFAULT'  )
   | 'FLASH_CACHE'  ( 'KEEP'  | 'NONE'  | 'DEFAULT'  )
   | 'ENCRYPT'
     )+
   ')'
  ;

storage_table_clause
  : 'WITH'   ( 'SYSTEM'  | 'USER'  ) 'MANAGED'  'STORAGE'  'TABLES'
   ;


striping_clause
  : ( 'FINE'  | 'COARSE'  )?
  ;

sub_av_clause
  : 'USING'  ( schema '.' )? base_av_name  hierarchies_clause?
   filter_clauses?  add_meas_clause?
  ;

subpartition_by_hash
  : 'SUBPARTITION'  'BY'  'HASH'   '(' column ( ',' column )* ')'
   ( 'SUBPARTITIONS'  integer
   ( 'STORE'  'IN'   '(' tablespace ( ',' tablespace )* ')'  )?
   | subpartition_template
   )?
  ;

subpartition_by_list
  : 'SUBPARTITION'  'BY'  'LIST'   '('  column ( ',' column)*  ')'   subpartition_template?
  ;

subpartition_by_range
  : 'SUBPARTITION'  'BY'  'RANGE'   '('  column ( ',' column)*  ')'  subpartition_template?
  ;

subpartition_extended_name
  : 'SUBPARTITION'  subpartition
  |
  'SUBPARTITION'  'FOR'   '('  subpartition_key_value ( ',' subpartition_key_value)*  ')'
  ;

subpartition_extended_names
    : (  'SUBPARTITION'  | 'SUBPARTITIONS'   )
  subpartition |  (  'FOR'   '('  subpartition_key_value ( ',' subpartition_key_value )*  ')'   )
   ( ',' subpartition |  (  'FOR'   '('  subpartition_key_value ( ',' subpartition_key_value )*  ')'   ) )*
  ;

subpartition_or_key_value
  : subpartition
  |
  'FOR'   '('  subpartition_key_value ( ',' subpartition_key_value )*  ')'
  ;

subpartition_spec
  : 'SUBPARTITION'   subpartition?   partitioning_storage_clause?
  ;

subpartition_template
  : 'SUBPARTITION'  'TEMPLATE'
     '('   (  range_subpartition_desc ( ',' range_subpartition_desc)*
   | list_subpartition_desc ( ',' list_subpartition_desc)*
   | individual_hash_subparts ( ',' individual_hash_subparts)*
    )
    ')'  | hash_subpartition_quantity
  ;

subquery
    : (  query_block
  | subquery  (  'UNION'  ( 'ALL') ? | 'INTERSECT'  | 'MINUS'   )  'ALL'?   subquery
   (  (  'UNION'  ( 'ALL') ? | 'INTERSECT'  | 'MINUS'   )  'ALL'?   subquery )*
  |  '('  subquery  ')'
   )  order_by_clause?   row_limiting_clause?
  ;

subquery_factoring_clause
  : query_name  '(' ( c_alias ( ',' c_alias)*)? ')'  'AS'   '(' subquery ')'  search_clause? cycle_clause?
  ( ',' query_name  '(' ( c_alias ( ',' c_alias)*)? ')'  'AS'   '(' subquery ')'  search_clause? cycle_clause? )*
  ;

subquery_restriction_clause
  : 'WITH'   (  'READ'  'ONLY'
    | 'CHECK'  'OPTION'
     ) ( 'CONSTRAINT'  constraint )?
  ;

substitutable_column_clause
    : (   'ELEMENT'?   'IS'  'OF'   'TYPE'?    '('  'ONLY'  type  ')'
  |  'NOT'?   'SUBSTITUTABLE'  'AT'  'ALL'  'LEVELS'
    )
  ;

supplemental_db_logging
    : (  'ADD'  | 'DROP'   ) 'SUPPLEMENTAL'  'LOG'
    (  'DATA'
   | supplemental_id_key_clause
  | supplemental_plsql_clause
  | supplemental_subset_replication_clause
   )
  ;

supplemental_id_key_clause
  : 'DATA'
    '('   (  'ALL'  | 'PRIMARY'  'KEY'  | 'UNIQUE'  | 'FOREIGN'  'KEY'   )
   ( ','  (  'ALL'  | 'PRIMARY'  'KEY'  | 'UNIQUE'  | 'FOREIGN'  'KEY'   ) )*
   ')'
  'COLUMNS'
   ;

supplemental_log_grp_clause
  : 'GROUP'  log_group
   '(' column ( 'NO'  'LOG'  )?
   ( ',' column ( 'NO'  'LOG'  )? )* ')'
    'ALWAYS'? 
  ;

supplemental_logging_props
  : 'SUPPLEMENTAL'  'LOG'   (  supplemental_log_grp_clause
   | supplemental_id_key_clause
    )
  ;

supplemental_plsql_clause
  : 'DATA'  'FOR'  'PROCEDURAL'  'REPLICATION'
   ;

supplemental_subset_replication_clause
    : 'DATA'  'SUBSET'  'DATABASE'  'REPLICATION'
   ;

supplemental_table_logging
    : (  'ADD'  'SUPPLEMENTAL'  'LOG'
     (  supplemental_log_grp_clause | supplemental_id_key_clause  )
   ( 'SUPPLEMENTAL'  'LOG'
     (  supplemental_log_grp_clause | supplemental_id_key_clause  )
   )*
  | 'DROP'  'SUPPLEMENTAL'  'LOG'
     (  supplemental_id_key_clause | 'GROUP'  log_group  )
   ( 'SUPPLEMENTAL'  'LOG'
     (  supplemental_id_key_clause | 'GROUP'  log_group  )
   )*
   )
  ;

switch_logfile_clause
  : 'SWITCH'  'ALL'  'LOGFILES'  'TO'  'BLOCKSIZE'  integer
  ;

switchover_clause
  : 'SWITCHOVER'  'TO'  target_db_name ( 'VERIFY'  | 'FORCE'  )?
  ;

system_partitioning
  : 'PARTITION'  'BY'  'SYSTEM'  ( 'PARTITIONS'  integer
   | reference_partition_desc
   ( ',' reference_partition_desc )*
   )?
  ;

table_collection_expression
  : 'TABLE'   '(' collection_expression ')'  (  '(' + ')'  )?
  ;

table_compression
  : 'COMPRESS'
   | 'ROW'  'STORE'  'COMPRESS'  ( 'BASIC'  | 'ADVANCED'  )?
  | 'COLUMN'  'STORE'  'COMPRESS'  ( 'FOR'   (  'QUERY'  | 'ARCHIVE'   ) ( 'LOW'  | 'HIGH'  )? )?
   ( ( 'NO') ? 'ROW'  'LEVEL'  'LOCKING'  )?
  | 'NOCOMPRESS'
   ;

table_index_clause
  : ( schema '.' )? table  t_alias?
   '(' index_expr ( 'ASC'  | 'DESC'  )?
   ( ',' index_expr ( 'ASC'  | 'DESC'  )? )* ')'
    index_properties?
  ;

table_partition_description
    : (  (  'INTERNAL'  | 'EXTERNAL'   ) )?
   deferred_segment_creation?
   read_only_clause?
   indexing_clause?
   segment_attributes_clause?
  ( table_compression | prefix_compression )?
   inmemory_clause?
   ilm_clause?
  ( 'OVERFLOW'   segment_attributes_clause?  )?
  (  (  json_storage_clause
   | LOB_storage_clause
   | varray_col_properties
   | nested_table_col_properties
    )+
  )?
  ;

table_partitioning_clauses
    : (  range_partitions
  | list_partitions
  | hash_partitions
  | composite_range_partitions
  | composite_list_partitions
  | composite_hash_partitions
  | reference_partitioning
  | system_partitioning
  | consistent_hash_partitions
  | directory_based_partitions
  | composite_directory_based_partitions
  | consistent_hash_with_subpartitions
  | partitionset_clauses
   )
  ;

table_properties
    : column_properties?
   read_only_clause?
   indexing_clause?
   table_partitioning_clauses?
   attribute_clustering_clause?
  ( 'CACHE'  | 'NOCACHE'  )?
   result_cache_clause?
   parallel_clause?
  ( 'ROWDEPENDENCIES'  | 'NOROWDEPENDENCIES'  )?
  enable_disable_clause*
   row_movement_clause?
   logical_replication_clause?
   flashback_archive_clause?
  ( 'ROW'  'ARCHIVAL'  )?
  (  (  'AS'  subquery  ) |  (  'FOR'  'EXCHANGE'  'WITH'  'TABLE'  ( schema '.' )? table  ) )?
  ( ( 'FOR'  'STAGING'  )?
  ;

table_reference
    : (   (   (  'ONLY'   '(' query_table_expression ')'  | query_table_expression  )
    flashback_query_clause?
   ( pivot_clause | unpivot_clause | row_pattern_clause )?  )
  | containers_clause
  | shards_clause
   )
   t_alias?
  | values_clause
  ;

tablespace_clauses
    : (  'EXTENT'  'MANAGEMENT'  'LOCAL'
   | 'DATAFILE'  file_specification ( ',' file_specification )*
  | 'SYSAUX'  'DATAFILE'  file_specification ( ',' file_specification )*
  | default_tablespace
  | default_temp_tablespace
  | undo_tablespace
   )
  ;

tablespace_datafile_clauses
  : 'DATAFILES'  ( 'SIZE'  size_clause | autoextend_clause )+
  ;

tablespace_encryption_clause
  : 'ENCRYPTION'  (  (   tablespace_encryption_spec?  'ENCRYPT'   ) | 'DECRYPT'  )?
  ;

tablespace_encryption_spec
  : 'USING'  'encrypt_algorithm' 'MODE'  'cipher_mode'
  ;

tablespace_group_clause
  : 'TABLESPACE'  'GROUP'   (  tablespace_group_name | ''  )
  ;

tablespace_logging_clauses
    : (  logging_clause
  |  'NO'?   'FORCE'  'LOGGING'
    )
  ;

tablespace_retention_clause
  : 'RETENTION'   (  'GUARANTEE'  | 'NOGUARANTEE'   )
  ;

tablespace_state_clauses
    : (   (  'ONLINE'
    | 'OFFLINE'  ( 'NORMAL'  | 'TEMPORARY'  | 'IMMEDIATE'  )?
    )
   | 'READ'   (  'ONLY'  | 'WRITE'   )
   |  (  'PERMANENT'  | 'TEMPORARY'   )
   )
  ;

table_tags_clause
  : 'WITH'
     (
   ( 'CHECK'  | 'NOCHECK'  )  'ETAG'? 
   | 'INSERT'
    | 'NOINSERT'
    | 'UPDATE'
    | 'NOUPDATE'
    | 'DELETE'
    | 'NODELETE'
     )+
  ;

tempfile_reuse_clause
  : 'TEMPFILE'  'REUSE'
   ;

temporary_tablespace_clause
    : (   (  'TEMPORARY'  'TABLESPACE'  ( 'IF'  'NOT'  'EXISTS'  )?  )
  |  (  'LOCAL'  'TEMPORARY'  'TABLESPACE'  'FOR'   (  'ALL'  | 'LEAF'   )  )
   ) tablespace
  ( 'TEMPFILE'  file_specification ( ',' file_specification )* )?
   tablespace_group_clause?
   extent_management_clause?
   tablespace_encryption_clause?
  ;

tiering_clause
    : 'SEGMENT'  'TIER'  'TO'  'LOW_COST_TBS'
   ;

timebucket_optional_clause
    : 'ON'  'OVERFLOW'  'ROUND'
    | 'ON'  'OVERFLOW'  'ERROR'
    | 'LAST'  'DAY'  'OF'  'MONTH'
   ;

timeout_clause
  : 'DROP'  'AFTER'  integer  (  'M'  | 'H'   )
  ;

trace_file_clause
  : 'TRACE'
    ( 'AS'  'filename'  'REUSE'?   )?
   ( 'RESETLOGS'  | 'NORESETLOGS'  )?
  ;

tracking_statistics_clause
    : 'AFTER'  time_interval
    '('  'DAYS'
    | 'MONTHS'
    | 'YEARS'   ')'
   'OF'   'NO'?    '('  'ACCESS'  | 'MODIFICATION'  | 'CREATION'   ')'
  ;

truncate_partition_subpart
  : 'TRUNCATE'   (  partition_extended_names | subpartition_extended_names  )
   (  (  'DROP'   'ALL'?   | 'REUSE'   ) 'STORAGE'  )?
   ( update_index_clauses  parallel_clause?  )?  'CASCADE'? 
  ;

ts_file_name_convert
  : 'FILE_NAME_CONVERT'  '='     '('  'filename_pattern'',' 'replacement_filename_pattern'
   ( ',' 'filename_pattern'',' 'replacement_filename_pattern' )*  ')'
    'KEEP'? 
  ;

undo_mode_clause
  : 'LOCAL'  'UNDO'   (  'ON'  | 'OFF'   )
  ;

undo_tablespace
    : ( 'BIGFILE'  | 'SMALLFILE'  )?
  'UNDO'  'TABLESPACE'  tablespace
   ( 'DATAFILE'  file_specification ( ',' file_specification )*)?
  ;

undo_tablespace_clause
  : 'UNDO'  'TABLESPACE'  ( 'IF'  'NOT'  'EXISTS'  )? tablespace
   ( 'DATAFILE'  file_specification ( ',' file_specification )* )?
    extent_management_clause?
    tablespace_retention_clause?
    tablespace_encryption_clause?
  ;

undrop_disk_clause
  : 'UNDROP'  'DISKS'
   ;

union_op
  : 'UNION'  pathExpr '=' rhsExpr
   (  (  'IGNORE'  | 'ERROR'  | 'CREATE'  | 'NULL'   ) 'ON'  'MISSING'  )?
   (  (  'IGNORE'  | 'ERROR'  | 'NULL'   ) 'ON'  'NULL'  )?
  ;

unite_keystore
  : 'UNITE'  'KEYSTORE'  'INDENTIFIED'  'BY'  isolated_keystore_password
  'WITH'  'ROOT'  'KEYSTORE'  ( 'FORCE'  'KEYSTORE'  )?
  'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | united_keystore_password  )
  ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

unpivot_clause
  : 'UNPIVOT'  (  ( 'INCLUDE'  | 'EXCLUDE'  ) 'NULLS'  )?
   '('   (  column |  '('  column ( ',' column)*  ')'   )
   pivot_for_clause
   unpivot_in_clause
   ')'
  ;

unpivot_in_clause
  : 'IN'
    '('   (  column |  '('  column ( ',' column)*  ')'   )
   ( 'AS'   (  literal |  '('  literal ( ',' literal)*  ')'   ) )?
   ( ','  (  column |  '('  column ( ',' column)*  ')'   )
   ( 'AS'   ( literal |  '('  literal ( ',' literal)*  ')'   ) )?
   )*
   ')'
  ;

unusable_editions_clause
  : ( 'UNUSABLE'  'BEFORE'   (  'CURRENT'  'EDITION'  | 'EDITION'  edition  ) )?
  ( 'UNUSABLE'  'BEGINNING'  'WITH'   (  'CURRENT'  'EDITION'  | 'EDITION'  edition | 'NULL'  'EDITION'   ) )?
  ;

update_all_indexes_clause
  : 'UPDATE'  'INDEXES'
    (  '('  index  '('  update_index_partition
   | update_index_subpartition
    ')'
   ( ',' index  '('  update_index_partition
   | update_index_subpartition
    ')'
   )*
    ')'
   )?
  ;

update_global_index_clause
    : (  'UPDATE'  | 'INVALIDATE'   ) 'GLOBAL'  'INDEXES'
   ;

update_index_clauses
    : (  update_global_index_clause
  | update_all_indexes_clause
   )
  ;

update_index_partition
  : index_partition_description  index_subpartition_clause?
   ( ',' index_partition_description  index_subpartition_clause?  )*
  ;

update_index_subpartition
  : 'SUBPARTITION'   subpartition?
   ( 'TABLESPACE'  tablespace )?
  ( ',' 'SUBPARTITION'   subpartition?
   ( 'TABLESPACE'  tablespace )?
  )*
  ;

update_set_clause
  : 'SET'   (  column_value_pairs
   | 'VALUE'   '(' t_alias ')'  '='  (  expr |  '(' subquery ')'   )
    )
  ;

upgrade_table_clause
  : 'UPGRADE'  (  'NOT'?   'INCLUDING'  'DATA'  )?
    column_properties?
  ;

upper_bound
    : '('  unsigned_integer  ')'
  ;

use_key
  : 'USE'   'ENCRYPTION'?   'KEY'  'key_id'
   ( 'USING'  'TAG'  'tag' )?
   ( 'FORCE'  'KEYSTORE'  )?
   'IDENTIFIED'  'BY'   (  'EXTERNAL'  'STORE'  | keystore_password  )
   ( 'WITH'  'BACKUP'  ( 'USING'  'backup_identifier' )? )?
  ;

user_clauses
    : (  'ADD'  'USER'  user ( ',' 'user')*
  | 'DROP'  'USER'  user ( ',' 'user')* ( 'CASCADE') ?
  | 'REPLACE'  'USER'  'old_user' 'WITH'  'new_user' ( ',' 'old_user' 'WITH'  'new_user')*
   )
  ;

user_tablespaces_clause
  : 'USER_TABLESPACES'  '='     (   '('  'tablespace' ( ',' 'tablespace' )*  ')'
   | 'ALL'  ( 'EXCEPT'   '('  'tablespace' ( ',' 'tablespace' )*  ')'  )?
   | 'NONE'
     )
   ( 'SNAPSHOT'  'COPY'  | 'NO'  'DATA'  | 'COPY'  | 'MOVE'  | 'NOCOPY'  )?
  ;

usergroup_clauses
    : (  'ADD'  'USERGROUP'  'usergroup' 'WITH'  'MEMBER'  'user' ( ',' 'user')*
  | 'MODIFY'  'USERGROUP'  'usergroup'  (  'ADD'  | 'DROP'   ) 'MEMBER'  'user' ( ',' 'user')*
  | 'DROP'  'USERGROUP'  'usergroup'
   )
  ;

using_clause
  : 'USING'  ( schema '.' )? fact_table_or_view (  'AS'?   alias )?
  ;

using_function_clause
  : 'USING'  ( schema '.' )? ( package. | type. )? function_name
  ;

using_index_clause
  : 'USING'  'INDEX'
     (  ( schema '.' )? index
   |  '(' create_index_statement ')'
   | index_properties
    )
  ;

using_snapshot_clause
  : 'USING'  'SNAPSHOT'   (  snapshot_name | 'AT'  'SCN'  snapshot_'SCN'  | 'AT'  snapshot_timestamp  )
  ;

using_statistics_type
  : 'USING'   (  ( schema '.' )? statistics_type | 'NULL'   )
  ;

using_type_clause
  : 'USING'  ( schema '.' )? implementation_type  array_DML_clause?
  ;

validation_clauses
    : (  'VALIDATE'  'REF'  'UPDATE'  ( 'SET'  'DANGLING'  'TO'  'NULL'  )?
  | 'VALIDATE'  'STRUCTURE'
    ( 'CASCADE'   (  'FAST'  | 'COMPLETE'   (  'OFFLINE'  | 'ONLINE'   )  into_clause?   ) )?
   )
  ;

values_clause
    : '('  'VALUES'   '('  expr ( ',' expr )*  ')'  ( ','  '('  expr ( ',' expr)* ')'  )?  ')'
   ( ( 'AS') ? t_alias  '('  c_alias ( ',' c_alias )*  ')'  )?
    ')'
  ;

varray_col_properties
  : 'VARRAY'  varray_item
   (   substitutable_column_clause?  varray_storage_clause
  | substitutable_column_clause
   )
  ;

varray_storage_clause
  : 'STORE'  'AS'  ( 'SECUREFILE'  | 'BASICFILE') ? 'LOB'
    (  ( LOB_segname)?  '('  LOB_storage_parameters  ')'
  | LOB_segname
   )
  ;

vector_index_organization_clause
  : 'ORGANIZATION'   (  'INMEMORY'   'NEIGHBOR'?   'GRAPH'  |  'NEIGHBOR'?   'PARTITIONS'   )
    'WITH'?   ( 'DISTANCE'  metric name )?
  ;

vector_index_parameters_clause
  : ( 'PARAMETERS'   '('   (  vector_index_parameters_hnsw_clause
   | vector_index_parameters_ivf_clause
    )
    ')'
  )?
  ;

vector_index_parameters_hnsw_clause
  : 'TYPE'  'HNSW'  ','  (   'NEIGHBORS'?   | 'M'   ) max_closest_vectors_connected
   ','  'EFCONSTRUCTION'?   max_candidates_to_consider
  ;

vector_index_parameters_ivf_clause
  : 'TYPE'  'IVF'  ','  (  'NEIGHBOR'  'PARTITIONS'  number_of_partitions
   | ( 'SAMPLES_PER_PARTITION'  number_of_samples )?
   | ( 'MIN_VECTORS_PER_PARTITION'  min_number_of_vectors_per_partition)?
    )
  ;

vertex_pattern
     : '('  optional_element_pattern_filter  ')'
  ;

vertex_tables_clause
  : 'VERTEX'  'TABLES'   '(' vertex_table_definition+  ')'
  ;

vertex_tables_definition
  : graph_element_name_and_key  graph_table_label_and_properties?
  ;

vertex_table_reference
    : graph_element_name |
   graph_element_key 'REFERENCES'  graph_element_name  '('  column_name_list  ')'
  ;

virtual_column_definition
  : column ( datatype ( 'COLLATE'  column_collation_name )? )?
   ( 'VISIBLE'  | 'INVISIBLE'  )?
   ( 'GENERATED'  'ALWAYS'  )? 'AS'   '(' column_expression ')'  ( 'VIRTUAL'  | 'MATERIALIZED'  )?
    evaluation_edition_clause?   unusable_editions_clause?
   ( inline_constraint inline_constraint* )?
  ;

where_clause
  : 'WHERE'  condition
  ;

wildcard
  : ( id '.' )? id '.' '*'
  ;

window_clause
  : 'WINDOW'  window_name 'AS'   '('  window_specification  ')'
   ( ',' window_name 'AS'   '('  window_specification  ')' )*
  ;

window_expression
  : aggregate_function 'OVER'   '('  window_clause  ')'
  ;

windowing_clause
    : (  'ROWS'  | 'RANGE'  | 'GROUPS'  )
   (  'BETWEEN'
     (  'UNBOUNDED'  'PRECEDING'
    | 'CURRENT'  'ROW'
    | value_expr  (  'PRECEDING'  | 'FOLLOWING'   )
    )
   'AND'
     (  'UNBOUNDED'  'FOLLOWING'
    | 'CURRENT'  'ROW'
    | value_expr  (  'PRECEDING'  | 'FOLLOWING'   )
    )
  |  (  'UNBOUNDED'  'PRECEDING'
    | 'CURRENT'  'ROW'
    | value_expr 'PRECEDING'
     )
   )
  ( 'EXCLUDE'  'CURRENT'  'ROW'
    | 'EXCLUDE'  'GROUPS'
    | 'EXCLUDE'  'TIES'
    | 'EXCLUDE'  'NO'  'OTHERS'  )?
  ;

window_specification
    : existing_window_name?
    query_partition_clause?
    order_by_clause?
    windowing_clause?
  ;

with_clause
  : 'WITH'   plsql_declarations?   subquery_factoring_clause?
  ;

xml_attributes_clause
  : 'XMLATTRIBUTES'
     '('  ( 'ENTITYESCAPING'  | 'NOENTITYESCAPING'  )?
   ( 'SCHEMACHECK'  | 'NOSCHEMACHECK'  )?
   value_expr (  (  ( 'AS') ? c_alias  ) |  (  'AS'  'EVALNAME'  value_expr  ) )?
   ( ',' value_expr (  (  ( 'AS') ? c_alias  ) |  (  'AS'  'EVALNAME'  value_expr  ) )? )*
    ')'
  ;

xmlnamespaces_clause
  : 'XMLNAMESPACES'
     '('   (  string 'AS'  identifier  ) |  (  'DEFAULT'  string  )
   ( ','  (  string 'AS'  identifier  ) |  (  'DEFAULT'  string  ) )*
    ')'
  ;

xml_passing_clause
  : 'PASSING'  ( 'BY'  'VALUE'  )?
   expr ( 'AS'  identifier )?
   ( ',' expr ( 'AS'  identifier )?
   )*
  ;

xml_table_column
  : column
    (  'FOR'  'ORDINALITY'
    |  (  datatype | 'XMLTYPE'  (  '(' 'SEQUENCE'  ')'  'BY'  'REF'  )?  )
   ( 'PATH'  string )? ( 'DEFAULT'  expr )?
    )
  ;

xmlindex_clause
  : ( XDB.)? 'XMLINDEX'   local_XMLIndex_clause?
    parallel_clause?
    XMLIndex_parameters_clause?
  ;

xmlschema_spec
    : ( 'XMLSCHEMA'  XMLSchema_'URL'  )?
  'ELEMENT'   (  element | XMLSchema_'URL'  '#' element  )
   ( 'STORE'  'ALL'  'VARRAYS'  'AS'   (  'LOBS'  | 'TABLES'   ) )?
   (  (  'ALLOW'  | 'DISALLOW'   ) 'NONSCHEMA'  )?
   (  (  'ALLOW'  | 'DISALLOW'   ) 'ANYSCHEMA'  )?
  ;

xmltable_options
    : XML_passing_clause?
  ( 'RETURNING'  'SEQUENCE'  'BY'  'REF'  )?
  ( 'COLUMNS'  XML_table_column ( ',' XML_table_column)*)?
  ;

xmltype_column_properties
  : 'XMLTYPE'   'COLUMN'?   column
    XMLType_storage?
    XMLSchema_spec?
  ;

xmltype_storage
  : 'STORE'
    (  'AS'
    (  'OBJECT'  'RELATIONAL'
   | ( 'SECUREFILE'  | 'BASICFILE') ?
    (  'CLOB'  | (  'NOT'?   'TRANSPORTABLE'  )? 'BINARY'  'XML'   )
   (  (  LOB_segname (  '(' LOB_parameters ')'  )?
   |  '(' LOB_parameters ')'
    )
   )?
   )
  |  (  'ALL'  'VARRAYS'  'AS'   (  'LOBS'  | 'TABLES'   )  )
   )
  ;

xmltype_table
  : 'OF'  'XMLTYPE'
    (  '(' oject_properties ')'  )?
   ( 'XMLTYPE'  XMLType_storage )?
    XMLSchema_spec?
    XMLType_virtual_columns?
   ( 'ON'  'COMMIT'   (  'DELETE'  | 'PRESERVE'   ) 'ROWS'  )?
    OID_clause?
    OID_index_clause?
    physical_properties?
    table_properties?
  ;

xmltype_view_clause
  : 'OF'  'XMLTYPE'   XMLSchema_spec?
  'WITH'  'OBJECT'   (  'IDENTIFIER'  | 'ID'   )
    (  'DEFAULT'  |  '('  expr ( ',' expr )* ')'   )
  ;

xmltype_virtual_columns
  : 'VIRTUAL'  'COLUMNS'   '('  column 'AS'   '(' expr ')'  ( ',' column 'AS'   '(' expr ')'  )*  ')'
  ;

ym_iso_format
  : ( -)? 'P'  ( years 'Y'  )? ( months 'M') ? ( days 'D') ?
   ( 'T'  ( hours 'H') ? ( minutes 'M') ? ( seconds ( . frac_secs)? 'S'  )? )?
  ;

zero_downtime_software_patching_clauses
  : 'SWITCHOVER'  'LIBRARY'  path 'FOR'  'ALL'  'CONTAINERS'
   ;

zonemap_attributes
    : (  'TABLESPACE'  tablespace
  | 'SCALE'  integer
  | 'CACHE'  | 'NOCACHE'
    )+
  ;

zonemap_clause
    : (  'WITH'  'MATERIALIZED'  'ZONEMAP'  (  '('  zonemap_name  ')'  )?  )
  |
   (  'WITHOUT'  'MATERIALIZED'  'ZONEMAP'   )
  ;

zonemap_refresh_clause
  : 'REFRESH'
   ( 'FAST'  | 'COMPLETE'  | 'FORCE'  )?
  ( 'ON'   (  'DEMAND'  | 'COMMIT'  | 'LOAD'  | 'DATA'  'MOVEMENT'  | 'LOAD'  'DATA'  'MOVEMENT'   ) )?
  ;


digit
    : (  0 | ... | 9  )
  ;

   number
  : ( '+' | '-' )?
   (  digit digit* ( . )? ( digit digit* )?
  | . digit digit*
   )
  ( ( e | 'E'  )? ( '+' | '-' )? digit digit* )? ( f | 'F'  | d | 'D'  )?
  ;


  ;

  lower_case_name
     : (  lower_letter | _  ) name_continue_lower*
  ;

lower_letter
     : (  a | ... | z  )
  ;

upper_letter
    : (  'A'  | ... | 'Z'   )

string
  : (  ( 'N'  | n ) )?
   (  'c*'
  |  (  'Q'  | q  ) 'quote_delimiter c c* quote_delimiter'
   )
  ;

quoted_name
    : " any_char "
  ;
