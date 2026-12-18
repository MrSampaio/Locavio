//
//  SignUpView.swift
//  locavio
//
//  Created by Julio Sampaio on 26/09/26.
//
import Foundation
import SwiftUI
import SwiftData

struct SignUpView: View {
    
    private enum Field: Hashable {
        case name
        case document
    }
    
    @State private var signUpViewModel = SignUpViewModel()
    @FocusState private var focusedField: Field?
    
    @Environment(\.modelContext) private var context
    @Environment(AppleAuthManager.self) private var authManager
    
    
    @ViewBuilder
    var titleSection: some View {
        HStack {
            SignUpTitle(title: "Informações Pessoais", subtitle: "Precisamos de algumas informações para configurar seu perfil. Você poderá revisar essas informações depois nas configurações da conta.")
        }
        .padding(.horizontal, 40)
    }
    
    @ViewBuilder
    var nameRow: some View {
        HStack(alignment: .top) {
            Image(systemName: "person.fill")
                .foregroundStyle(.accent)

            VStack(alignment: .leading) {
                Text("Nome")
                    .font(.subheadline.bold())

                TextField("Seu nome completo", text: $signUpViewModel.fullName)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: .name)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    @ViewBuilder
    var documentSection: some View {
        VStack(alignment: .center, spacing: 12) {
            VStack(spacing: 16) {
                
                if signUpViewModel.needsFullName {
                    nameRow
                    
                    Divider()
                        .padding(.horizontal, 50)
                }
                
                DocumentTypePicker(selection: $signUpViewModel.selectedDocumentType)
                
                Divider()
                    .padding(.horizontal, 50)
                
                DocumentTextField(text: $signUpViewModel.documentNumber, documentType: signUpViewModel.selectedDocumentType)
                    .focused($focusedField, equals: .document)
            }
            .padding(16)
            .background(Color(.bgForm))
            .cornerRadius(34)
            .padding(.horizontal, 24)
            .onChange(of: signUpViewModel.documentNumber) {
                oldValue,
                newValue in
                let maskedText = signUpViewModel.maskDocument(
                    text: newValue,
                    type: signUpViewModel.selectedDocumentType
                )
                
                if signUpViewModel.documentNumber != maskedText {
                    signUpViewModel.documentNumber = maskedText
                }
            }
            .onChange(of: signUpViewModel.selectedDocumentType) { oldValue, newValue in
                signUpViewModel.documentNumber = ""
            }
            
            VStack(alignment: .center) {
                TipsText(text: "Utilizamos seu documento exclusivamente para sua identificação e ele não será compartilhado com outros usuários.")
                
                ComponentButton(
                    textButton: "Começar",
                    action: {
                        signUpViewModel.saveDocument(
                            document: signUpViewModel.documentNumber,
                            documentType: signUpViewModel.selectedDocumentType,
                            context: context,
                            authManager: authManager
                        )
                    }
                )
                .padding(.horizontal, 65)
//                .disabled(!signUpViewModel.isValid)
                
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 24)
        .background(.bgBox, in: RoundedRectangle(cornerRadius: 38))
        .padding(.horizontal, 16)
    }
    
    
    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 24) {
                titleSection
                documentSection
            }
            .padding(.top, focusedField == nil ? 100 : 16)
            .animation(.easeInOut(duration: 0.25), value: focusedField)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background {
            Color(UIColor.appBg)
                .ignoresSafeArea()
        }
        .dismissKeyboardOnTap()
        .alert(
            "Erro no Cadastro",
            isPresented: $signUpViewModel.showAlert
        ) {
            Button("Entendi", role: .cancel) { }
        } message: {
            Text(signUpViewModel.alertMessage)
        }
        .task {
            signUpViewModel.loadOwner(
                context: context,
                authManager: authManager
            )
        }
    }
}

#Preview {
    SignUpView()
        .environment(AppleAuthManager())
}
