const CompanyModel = require("../../models/companyModel");

async function deleteCompanyService(nit) {
    const existingCompany = await CompanyModel.getCompaniesByNit(nit);
    if (!existingCompany) {
        throw new Error("Empresa no encontrada.");
    }

    return await CompanyModel.deleteCompany(nit);
}

module.exports = deleteCompanyService;
