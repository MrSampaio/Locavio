//
//  PropertyContractSection.swift
//  locavio
//
//  Created by Guilherme Alves de Souza on 12/10/26.
//

import SwiftUI
import QuickLook
import UniformTypeIdentifiers

///Trabalha em cima do `contractDraft` do view model.
struct PropertyContractSection: View {
    
    @Environment(PropertiesViewModel.self) private var viewModel
    
    @State private var isImporting = false
    @State private var previewURL: URL?
    @State private var showAlert = false
    
    var onError: (Error) -> Void
    
    private var tenantExist: Bool {
        let propertyDraft = viewModel.propertyDraft
        
        return !propertyDraft.tenantCPF.isEmpty &&
        !propertyDraft.tenantName.isEmpty &&
        !propertyDraft.tenantPhone.isEmpty
    }
    
    var body: some View {
        Section("Contrato") {
            if tenantExist {
                ContractComponent(
                    contractName: viewModel.contractDraft?.title,
                    attachmentDate: viewModel.contractDraft?.createdAt) {
                        if viewModel.contractDraft == nil {
                            isImporting = true
                        } else {
                            showAlert = true
                        }
                    } onOpen: {
                        previewURL = viewModel.makeContractPreviewURL()
                    }
                    .fileImporter(isPresented: $isImporting, allowedContentTypes: [.pdf]) { result in
                        switch result {
                        case .success(let url):
                            do {
                                try viewModel.importContract(from: url)
                            } catch {
                                onError(error)
                            }
                        case .failure(let failure):
                            onError(failure)
                        }
                    }
                    .quickLookPreview($previewURL)
                    .alert("Atenção!", isPresented: $showAlert) {
                        Button("Cancelar", role: .cancel) {}
                        
                        Button("Remover", role: .destructive) {
                            viewModel.removeContractDraft()
                        }
                    } message: {
                        Text("Você tem certeza que deseja remover o contrato?")
                    }
            } else {
                HStack(spacing: 10) {
                    
                    Image(systemName: "person.slash")
                        .foregroundStyle(.secondary)
                        .font(.body)
                    
                    Text("Para adicionar um contrato, primeiro preencha os campos do inquilino!")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
