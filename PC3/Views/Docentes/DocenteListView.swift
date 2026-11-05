import SwiftUI
import SwiftData

struct DocenteListView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var viewModel = DocenteViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let mensaje = viewModel.mensajeError {
                    Text(mensaje)
                        .font(.callout)
                        .foregroundStyle(.red)
                        .padding()
                }

                contenido
            }
            .navigationTitle("Docentes")
            .searchable(
                text: $viewModel.busqueda,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Buscar docentes"
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.prepararCreacion()
                    } label: {
                        Label("Agregar docente", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.mostrarFormulario) {
                DocenteFormView(viewModel: viewModel)
            }
        }
        .task {
            viewModel.cargar(context: modelContext)
        }
    }

    @ViewBuilder
    private var contenido: some View {
        if viewModel.docentes.isEmpty {
            ContentUnavailableView(
                "Sin docentes",
                systemImage: "person.2",
                description: Text("Toca + para registrar al primer docente.")
            )
        } else if viewModel.docentesFiltrados.isEmpty {
            ContentUnavailableView(
                "Sin resultados",
                systemImage: "magnifyingglass",
                description: Text("Prueba con otro nombre, correo o especialidad.")
            )
        } else {
            List(viewModel.docentesFiltrados) { docente in
                Button {
                    viewModel.prepararEdicion(docente)
                } label: {
                    DocenteRowView(docente: docente)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
        }
    }
}

#Preview {
    DocenteListView()
        .modelContainer(for: Docente.self, inMemory: true)
}
