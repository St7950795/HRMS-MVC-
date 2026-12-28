using System;
using System.Collections.Generic;
using System.Globalization;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using HRMS.Interface;
using HRMS.Models;

namespace HRMS.Service
{
    public class MasterPayrollService : IMasterPayrollService
    {
        private readonly string connStr;

        public MasterPayrollService(IConfiguration configuration)
        {
            connStr = configuration.GetConnectionString("Hrms")!;
        }

        private SqlConnection OpenConn()
        {
            var conn = new SqlConnection(connStr);
            conn.Open();
            return conn;
        }

        private string RunMsg(string q)
        {
            using var conn = OpenConn();
            using var cmd = new SqlCommand(q, conn);
            return cmd.ExecuteScalar()?.ToString() ?? "Operation Completed";
        }

        public List<PayrollDeptItemModel> GetDepartments()
        {
            var list = new List<PayrollDeptItemModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetDepartment", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new PayrollDeptItemModel
                {
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public List<PayrollDesigItemModel> GetDesignationsByDepartment(int departmentId)
        {
            var list = new List<PayrollDesigItemModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand($"exec dbo.sp_GetDesignationByDepartment {departmentId}", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new PayrollDesigItemModel
                {
                    DesignationId = int.Parse(r["DesignationId"].ToString()!),
                    DepartmentId = departmentId,
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public List<PayrollDesigItemModel> GetAllDesignations()
        {
            var list = new List<PayrollDesigItemModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("SELECT DesignationId, DepartmentId, Name FROM Designations ORDER BY Name", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new PayrollDesigItemModel
                {
                    DesignationId = int.Parse(r["DesignationId"].ToString()!),
                    DepartmentId = r["DepartmentId"] == DBNull.Value ? 0 : int.Parse(r["DepartmentId"].ToString()!),
                    Name = r["Name"].ToString()!
                });
            }
            return list;
        }

        public List<MasterEarningTypeModel> GetEarningTypes()
        {
            var list = new List<MasterEarningTypeModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Payroll_GetEarningTypes", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new MasterEarningTypeModel
                {
                    EarntypeId = int.Parse(r["EarntypeId"].ToString()!),
                    EarningName = r["EarningName"].ToString()!
                });
            }
            return list;
        }

        public string AddEarningType(string earningName)
        {
            string name = (earningName ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_AddEarningType N'{name}'");
        }

        public string UpdateEarningType(int earningTypeId, string earningName)
        {
            string name = (earningName ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_UpdateEarningType {earningTypeId}, N'{name}'");
        }

        public string DeleteEarningType(int earningTypeId)
        {
            return RunMsg($"exec dbo.sp_DeleteEarningType {earningTypeId}");
        }

        public List<MasterEarningRuleModel> GetEarnings()
        {
            var list = new List<MasterEarningRuleModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetEarnings", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new MasterEarningRuleModel
                {
                    EarningsId = int.Parse(r["EarningsId"].ToString()!),
                    EarntypeId = int.Parse(r["EarntypeId"].ToString()!),
                    EarningName = r["EarningName"].ToString()!,
                    EarningsPercentage = decimal.Parse(r["EarningsPercentage"].ToString()!),
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    DepartmentName = r["DepartmentName"].ToString()!,
                    DesignationId = int.Parse(r["DesignationId"].ToString()!),
                    DesignationName = r["DesignationName"].ToString()!,
                    CreatedAt = r["CreatedAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["CreatedAt"])
                });
            }
            return list;
        }

        public string AddEarning(int earntypeId, decimal percentage, int departmentId, int designationId, string createdBy)
        {
            string pctSql = percentage.ToString(CultureInfo.InvariantCulture);
            string by = (createdBy ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_AddEarning {earntypeId}, {pctSql}, {departmentId}, {designationId}, N'{by}'");
        }

        public string UpdateEarning(int earningsId, int earntypeId, decimal percentage, int departmentId, int designationId, string modifiedBy)
        {
            string pctSql = percentage.ToString(CultureInfo.InvariantCulture);
            string by = (modifiedBy ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_Payroll_UpdateEarning {earningsId}, {earntypeId}, {pctSql}, {departmentId}, {designationId}, N'{by}'");
        }

        public string DeleteEarning(int earningsId)
        {
            return RunMsg($"exec dbo.sp_Payroll_DeleteEarning {earningsId}");
        }

        public List<MasterDeductionTypeModel> GetDeductionTypes()
        {
            var list = new List<MasterDeductionTypeModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_Payroll_GetDeductionTypes", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new MasterDeductionTypeModel
                {
                    DeductionTypeId = int.Parse(r["DeductionTypeId"].ToString()!),
                    DeductionsName = r["DeductionsName"].ToString()!
                });
            }
            return list;
        }

        public string AddDeductionType(string deductionName)
        {
            string name = (deductionName ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_AddDeductionType N'{name}'");
        }

        public string UpdateDeductionType(int deductionTypeId, string deductionsName)
        {
            string name = (deductionsName ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_Payroll_UpdateDeductionType {deductionTypeId}, N'{name}'");
        }

        public string DeleteDeductionType(int deductionTypeId)
        {
            return RunMsg($"exec dbo.sp_DeleteDeductionType {deductionTypeId}");
        }

        public List<MasterDeductionRuleModel> GetDeductions()
        {
            var list = new List<MasterDeductionRuleModel>();
            using var conn = OpenConn();
            using var cmd = new SqlCommand("exec dbo.sp_GetDeductions", conn);
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                list.Add(new MasterDeductionRuleModel
                {
                    DeductionId = int.Parse(r["DeductionId"].ToString()!),
                    DeductionTypeId = int.Parse(r["DeductionTypeId"].ToString()!),
                    DeductionsName = r["DeductionsName"].ToString()!,
                    DeductionPercentage = decimal.Parse(r["DeductionPercentage"].ToString()!),
                    DepartmentId = int.Parse(r["DepartmentId"].ToString()!),
                    DepartmentName = r["DepartmentName"].ToString()!,
                    DesignationId = int.Parse(r["DesignationId"].ToString()!),
                    DesignationName = r["DesignationName"].ToString()!,
                    CreatedAt = r["CreatedAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["CreatedAt"])
                });
            }
            return list;
        }

        public string AddDeduction(int deductionTypeId, decimal percentage, int departmentId, int designationId, string createdBy)
        {
            string pctSql = percentage.ToString(CultureInfo.InvariantCulture);
            string by = (createdBy ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_Payroll_AddDeduction {deductionTypeId}, {pctSql}, {departmentId}, {designationId}, N'{by}'");
        }

        public string UpdateDeduction(int deductionId, int deductionTypeId, decimal percentage, int departmentId, int designationId, string modifiedBy)
        {
            string pctSql = percentage.ToString(CultureInfo.InvariantCulture);
            string by = (modifiedBy ?? "").Replace("'", "''");
            return RunMsg($"exec dbo.sp_Payroll_UpdateDeduction {deductionId}, {deductionTypeId}, {pctSql}, {departmentId}, {designationId}, N'{by}'");
        }

        public string DeleteDeduction(int deductionId)
        {
            return RunMsg($"exec dbo.sp_Payroll_DeleteDeduction {deductionId}");
        }
    }
}