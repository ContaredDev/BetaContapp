const CompanyModel = require("../../models/companyModel");

async function updateCompanyService(nit, razon_social, email_asociado) {
    const existingCompany = await CompanyModel.getCompaniesByNit(nit);
    if (!existingCompany) {
        throw new Error("Empresa no encontrada.");
    }

    return await CompanyModel.updateCompany(nit, razon_social, email_asociado);
}

module.exports = updateCompanyService;
