import SwiftUI
import SwiftData

struct DocenteFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var viewModel: DocenteViewModel

    @State private var confirmarEliminacion = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Información personal") {
                    TextField("Nombre", text: $viewModel.nombre)
                        .textContentType(.givenName)
                        .textInputAutocapitalization(.words)

                    TextField("Apellido", text: $viewModel.apellido)
                        .textContentType(.familyName)
                        .textInputAutocapitalization(.words)

                    TextField("Correo electrónico", text: $viewModel.correo)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Teléfono", text: $viewModel.telefono)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)

                    DatePicker(
                        "Nacimiento",
                        selection: $viewModel.fechaNacimiento,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                }

                Section {
                    TextField(
                        "Especialidad",
                        text: $viewModel.especialidad
                    )
                    .textInputAutocapitalization(.words)

                    DatePicker(
                        "Contratación",
                        selection: $viewModel.fechaContratacion,
                        in: ...Date(),
                        displayedComponents: .date
                    )

                    Toggle("Activo", isOn: $viewModel.activo)
                } header: {
                    Text("Información profesional")
                } footer: {
                    Text(
                        """
                        Completa todos los campos. Usa un correo válido \
                        y un teléfono de 7 a 15 dígitos. La contratación \
                        debe ser igual o posterior al nacimiento.
                        """
                    )
                }

                if let mensaje = viewModel.mensajeError {
                    Section {
                        Text(mensaje)
                            .foregroundStyle(.red)
                    }
                }

                if viewModel.estaEditando {
                    Section {
                        Button("Eliminar docente", role: .destructive) {
                            confirmarEliminacion = true
                        }
                    }
                }
            }
            .navigationTitle(
                viewModel.estaEditando ? "Editar docente" : "Nuevo docente"
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        if viewModel.guardar(context: modelContext) {
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.formularioValido)
                }
            }
            .confirmationDialog(
                "¿Eliminar este docente?",
                isPresented: $confirmarEliminacion,
                titleVisibility: .visible
            ) {
                Button("Eliminar docente", role: .destructive) {
                    if viewModel.eliminar(context: modelContext) {
                        dismiss()
                    }
                }

                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Esta acción eliminará el registro permanentemente.")
            }
        }
    }
}
