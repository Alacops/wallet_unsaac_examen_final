import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/errors/wallet_data_exception.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Repositorio de producción sobre Cloud Firestore.
///
/// Modelo de datos:
/// ```text
/// users/{uid}/transactions/{txId}
///   title:    string
///   category: string
///   amount:   number (positivo)
///   type:     "income" | "expense"
///   date:     Timestamp
/// ```
///
/// El `uid` se obtiene de [uidProvider], que en la aplicación lee el usuario
/// autenticado. El repositorio nunca acepta un `uid` desde la interfaz: la
/// ruta se deriva de la sesión. Las reglas de `firestore.rules` deben exigir
/// que `request.auth.uid == uid`.
///
/// Implementa el contrato [WalletRepository] sobre Cloud Firestore. La capa de
/// presentación no distingue entre esta clase y el repositorio en memoria: el
/// stream es la fuente de verdad y las escrituras no devuelven el resumen.
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({
    required FirebaseFirestore firestore,
    required String Function() uidProvider,
  }) : _firestore = firestore,
       _uidProvider = uidProvider;

  final FirebaseFirestore _firestore;
  final String Function() _uidProvider;

  String get _uid {
    final uid = _uidProvider().trim();
    if (uid.isEmpty) {
      throw const WalletDataException(
        'No hay una sesión activa para leer la billetera.',
      );
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(_uid).collection('transactions');

  @override
  Stream<WalletSummary> watchSummary() {
    // La consulta se ordena por `date` descendente en el servidor y se emite en
    // cada cambio, incluida la colección vacía.
    return _collection
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => WalletSummary(
            movements: snapshot.docs
                .map((doc) => MovementMapper.fromFirestore(doc.id, doc.data()))
                .toList(),
          ),
        );
  }

  @override
  Future<void> addMovement(Movement movement) async {
    // Si el movimiento no trae id, Firestore genera uno con `doc()`. El id del
    // documento es la fuente de verdad: no se guarda dentro del documento.
    final collection = _collection;
    final document = movement.id.isEmpty
        ? collection.doc()
        : collection.doc(movement.id);
    await document.set(MovementMapper.toFirestore(movement));
  }

  @override
  Future<void> updateMovement(Movement movement) async {
    if (movement.id.isEmpty) {
      throw const WalletDataException(
        'El movimiento no tiene un identificador válido.',
      );
    }
    final document = _collection.doc(movement.id);
    final snapshot = await document.get();
    if (!snapshot.exists) {
      throw const WalletDataException(
        'El movimiento que intentas actualizar no existe.',
      );
    }
    await document.update(MovementMapper.toFirestore(movement));
  }

  @override
  Future<void> removeMovement(String movementId) async {
    // `delete` sobre un documento inexistente no falla: la baja es idempotente.
    if (movementId.isEmpty) return;
    await _collection.doc(movementId).delete();
  }

  @override
  Future<void> clearMovements() async {
    final snapshot = await _collection.get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }
}
