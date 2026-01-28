// routes/companies/createCompany.js
const CompanyModel = require("../../models/companyModel");
const RepresentanteModel = require("../../models/representativeModel");

async function createCompanyService(
  nit,
  razon_social,
  email_asociado,
  id_representante,
  tipo_id,
  nombres,
  apellidos,
  numero_celular,
  suplente
) {
  // Verifica si ya existe la empresa
  const existingCompany = await CompanyModel.checkCompanyByNIT(nit);
  if (existingCompany) {
    throw new Error("La empresa ya está registrada.");
  }

  // Crear la empresa primero
  const company = await CompanyModel.createCompany(nit, razon_social, email_asociado);

  // Verifica si el representante ya existe
  let representante = await RepresentanteModel.findRepresentativeById(id_representante);
  if (!representante) {
    // Crear el representante y asociarlo con la empresa recién creada
    representante = await RepresentanteModel.createRepresentante(
      id_representante,
      tipo_id,
      nombres,
      apellidos,
      email_asociado, // Se usa el mismo email de la empresa
      numero_celular,
      suplente,
      nit // Se pasa el NIT de la empresa recién creada
    );
  }

  return { company, representante };
}


module.exports = createCompanyService;
