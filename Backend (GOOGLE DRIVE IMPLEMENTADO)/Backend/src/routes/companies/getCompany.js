const CompanyModel = require("../../models/companyModel");

async function getAllCompaniesService() {
    return await CompanyModel.getAllCompanies();
}

async function getCompaniesByEmailService(email_asociado) {
    return await CompanyModel.getCompaniesByEmail(email_asociado);
}

async function getCompaniesByNitService(nit) {
    return await CompanyModel.getCompaniesByNit(nit);
}

module.exports = { getAllCompaniesService, getCompaniesByEmailService, getCompaniesByNitService };
