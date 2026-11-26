export type Employee={id:string;name:string;email:string;pod:string;role:string;weeklyOff:number;status:'Active'|'Inactive'};
export type Brand={id:string;name:string;industry:string;rule:'all'|'no-holidays'|'weekdays';processes:string[];minCoverage:number};
export type Assignment={id:string;employeeId:string;brandId:string;process:string};
export type Leave={id:string;employeeId:string;date:string;type:string;status:'Approved'|'Pending'|'Rejected'};
export type Entry={id:string;employeeId:string;date:string;status:'Working'|'Weekly off'|'Leave'|'Holiday';brandIds:string[]};
export type Data={employees:Employee[];brands:Brand[];assignments:Assignment[];leaves:Leave[];holidays:string[];entries:Entry[];generatedMonth:string|null};