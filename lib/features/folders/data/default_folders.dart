import 'package:docuscan/features/folders/domain/folder.dart';

abstract final class DefaultFolders {
  static const personal = DocumentFolder(
    id: 'folder.personal',
    name: 'Personal',
    isDefault: true,
  );
  static const work = DocumentFolder(
    id: 'folder.work',
    name: 'Work',
    isDefault: true,
  );
  static const receipts = DocumentFolder(
    id: 'folder.receipts',
    name: 'Receipts',
    isDefault: true,
  );
  static const invoices = DocumentFolder(
    id: 'folder.invoices',
    name: 'Invoices',
    isDefault: true,
  );
  static const contracts = DocumentFolder(
    id: 'folder.contracts',
    name: 'Contracts',
    isDefault: true,
  );
  static const other = DocumentFolder(
    id: 'folder.other',
    name: 'Other',
    isDefault: true,
  );

  static const all = [personal, work, receipts, invoices, contracts, other];
}
