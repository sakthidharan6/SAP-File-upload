@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Root View for 22AD070'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZI_FILE_STORE
 as select from zfile_store
{
 key file_id as FileId,
 file_name as FileName,

 @Semantics.mimeType: true
 mime_type as MimeType,

 file_size as FileSize,

 @Semantics.largeObject: {
 mimeType: 'MimeType',
 fileName: 'FileName',
 contentDispositionPreference: #ATTACHMENT
 }
 file_data as FileData,

 @Semantics.user.createdBy: true
 created_by as CreatedBy,

 @Semantics.systemDateTime.createdAt: true
 created_at as CreatedAt
}
