import type {Data,Employee,Brand,Assignment} from './types';
const names=['Aarav Mehta','Ananya Shah','Vivaan Patel','Diya Kapoor','Aditya Rao','Isha Nair','Arjun Singh','Sara Khan','Reyansh Jain','Myra Gupta','Kabir Das','Aadhya Joshi','Ishaan Verma','Kiara Menon','Rohan Shah','Avni Desai','Dev Malhotra','Saanvi Iyer','Neil Thomas','Tara Bose','Yash Kulkarni','Meera Sethi','Rudra Bhat','Anika Roy','Atharv Mishra','Zoya Ali','Krish Bansal','Pari Chawla','Dhruv Sen','Navya Reddy'];
const pods=['North Pod','South Pod','Central Pod'];
export const seed=():Data=>{
 const employees:Employee[]=names.map((name,i)=>({id:`EMP-${String(i+1).padStart(3,'0')}`,name,email:name.toLowerCase().replace(' ','.')+'@example.com',pod:pods[i%3],role:i%8===0?'Pod Lead':'Operations Associate',weeklyOff:[0,1,2,3,4,5,6][i%7],status:'Active'}));
 const brands:Brand[]=[
  {id:'BR-01',name:'Northstar Living',industry:'Home & Living',rule:'all',processes:['Customer Support','ACC'],minCoverage:1},
  {id:'BR-02',name:'Mellow Skin',industry:'Beauty',rule:'no-holidays',processes:['Customer Support'],minCoverage:1},
  {id:'BR-03',name:'Urban Thread',industry:'Fashion',rule:'weekdays',processes:['Customer Support','NDR'],minCoverage:1},
  {id:'BR-04',name:'Daily Harvest Co.',industry:'Food & Beverage',rule:'all',processes:['Customer Support'],minCoverage:1},
  {id:'BR-05',name:'Form & Function',industry:'Fitness',rule:'no-holidays',processes:['Customer Support','ACC','NDR'],minCoverage:1},
  {id:'BR-06',name:'Little Loom',industry:'Kids',rule:'weekdays',processes:['Customer Support'],minCoverage:1},
  {id:'BR-07',name:'Glow Theory',industry:'Beauty',rule:'all',processes:['Customer Support'],minCoverage:1},
  {id:'BR-08',name:'The Good Pantry',industry:'Grocery',rule:'no-holidays',processes:['Customer Support','NDR'],minCoverage:1},
  {id:'BR-09',name:'Stride Supply',industry:'Sports',rule:'weekdays',processes:['Customer Support'],minCoverage:1},
  {id:'BR-10',name:'Casa Verde',industry:'Home & Living',rule:'all',processes:['Customer Support','ACC'],minCoverage:1}
 ];
 const assignments:Assignment[]=[];
 // Eight single-resource brands; two multi-resource brands with separated and overlapping processes.
 brands.forEach((b,i)=>{const primary=i;assignments.push({id:`AS-${assignments.length+1}`,employeeId:employees[primary].id,brandId:b.id,process:b.processes[0]});if(i===0)assignments.push({id:`AS-${assignments.length+1}`,employeeId:employees[primary].id,brandId:b.id,process:'ACC'});});
 const extra=[{e:10,b:4,p:'ACC'},{e:11,b:4,p:'NDR'},{e:12,b:7,p:'NDR'},{e:13,b:7,p:'Customer Support'},{e:14,b:9,p:'ACC'},{e:15,b:9,p:'Customer Support'},{e:16,b:0,p:'Customer Support'},{e:17,b:0,p:'Customer Support'}];
 extra.forEach(x=>assignments.push({id:`AS-${assignments.length+1}`,employeeId:employees[x.e].id,brandId:brands[x.b].id,process:x.p}));
 return {employees,brands,assignments,leaves:[{id:'LV-01',employeeId:'EMP-006',date:'2026-11-27',type:'Casual leave',status:'Approved'},{id:'LV-02',employeeId:'EMP-014',date:'2026-11-28',type:'Planned leave',status:'Pending'}],holidays:['2026-11-14','2026-11-25'],entries:[],generatedMonth:null};
};