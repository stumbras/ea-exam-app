/* ===== Colorado-law gap pack · Dec 19, 2026 · Solving Life LLC, original wording.
   Nine Colorado-law topics missing from the Life, Health and Casualty banks:
   attorney-in-fact replacement consent (C.R.S. 10-7-707(1)(e)), suicide statute vs accidental death rider (10-7-109),
   creditor proceeds above the debt (10-7-704(1)(i)), Medicare supplement outline of coverage at application (10-18-106(1)),
   LTC 90-day reinstatement after lapse with cognitive impairment (10-19-107(2)(b)), temporary partial disability (8-42-106),
   auto liability-limit disclosure penalty (10-3-1117(2)-(3)), UMPD lesser of ACV or repair (10-4-610(1)),
   UM/UIM no setoff for MedPay or health insurance (10-4-609(1)(c)).
   Facts checked Dec 19, 2026 against the Colorado Revised Statutes. Right answer is never the longest choice. ===== */
(function(){
const Life=(lv,s,c,w,e)=>Q(25,6,lv,s,c,w,e);
const Health=(lv,s,c,w,e)=>Q(22,7,lv,s,c,w,e);
const Cas=(lv,s,c,w,e)=>Q(24,6,lv,s,c,w,e);

/* ---------- CO Life (part 25, domain 6) ---------- */
Life(2,"Under Colorado law, an attorney-in-fact acting under a power of attorney may consent to life insurance on the person who appointed them only when:","The new policy replaces existing coverage and total insurance stays the same or drops",[
  "The new policy raises the total amount of life insurance on that person's life",
  "A court first names the attorney-in-fact as guardian of the person",
  "The attorney-in-fact is also named as the irrevocable beneficiary"
],"C.R.S. 10-7-707(1)(e): an attorney-in-fact may consent only to replace one or more policies with one or more new policies, and only if the aggregate amount of life insurance on the person stays the same or decreases. The attorney-in-fact cannot use that authority to buy extra coverage.");

Life(3,"A Colorado life policy has been in force for 14 months and includes an accidental death rider. The insured dies by suicide while sane. What does Colorado's suicide statute do?","It does not apply to the accidental death rider or other accidental-death provisions",[
  "It forces the accidental death rider to pay double the face amount",
  "It applies the one-year suicide rule to the rider and the base policy alike",
  "It voids the whole policy, including the base life insurance benefit"
],"C.R.S. 10-7-109 makes suicide no defense to a life policy after the first policy year, but the same section says it does not apply to accident insurance or to parts of a life policy that insure specifically against accidental death. After year one the base life benefit is still payable; the accidental death rider is judged under its own accident terms.");

Life(2,"A Colorado lender is paid life insurance proceeds on a borrower. The payout is larger than the remaining debt plus reasonable interest and service charges. The extra proceeds must go to:","The estate of the insured borrower",[
  "The lender, because it was named as beneficiary",
  "The Division of Insurance as unclaimed funds",
  "The insurer, as unused premium on the loan"
],"C.R.S. 10-7-704(1)(i): a creditor's insurable interest is limited to the debt owed plus reasonable interest and service charges. Proceeds above the total outstanding debt are paid to the estate of the individual insured.");

/* ---------- CO Health (part 22, domain 7) ---------- */
Health(2,"When must a Colorado Medicare supplement outline of coverage be delivered to the applicant?","At the time the application is made",[
  "Only when the issued policy is delivered",
  "Within 30 days after the free look ends",
  "On the first premium due date"
],"C.R.S. 10-18-106(1): no individual Medicare supplement policy or certificate may be delivered or issued for delivery in Colorado unless the outline of coverage is delivered to the applicant at the time application is made. The outline is a summary of benefits, limits, and renewal terms.");

Health(2,"A Colorado long-term care policy lapses for unpaid premium. The policyholder has a cognitive impairment and had been paying premiums regularly. The statute gives a reinstatement period of:","90 days, with the same benefits, terms, and premiums",[
  "30 days, and a new waiting period starts over",
  "6 months, but only at a higher renewal premium",
  "No reinstatement once the grace period has ended"
],"C.R.S. 10-19-107(2)(b): a long-term care policy must provide a 90-day reinstatement period for policyholders who let the policy lapse for nonpayment, who have a cognitive impairment, and who regularly paid the required premiums. The reinstated policy keeps the same benefits, terms, and premiums.");

/* ---------- CO Casualty (part 24, domain 6) ---------- */
Cas(3,"A Colorado worker's average weekly wage was $900 before a work injury. Light-duty work now pays $600 a week. Ignoring the state maximum, weekly temporary partial disability pays:","$200",[
  "$300",
  "$400",
  "$600"
],"C.R.S. 8-42-106(1): temporary partial disability pays 66 2/3 percent of the difference between the average weekly wage at the time of injury and the average weekly wage while temporarily partially disabled. Two-thirds of $300 is $200, not to exceed 91 percent of the state average weekly wage.");

Cas(2,"A Colorado auto insurer gets a claimant's written request for liability policy limits and does not disclose them. The $100-a-day penalty starts:","On day 31 after the insurer received the written request",[
  "On day 10 after the insurer received the request",
  "On day 30, the last day of the disclosure window",
  "Only after a court enters a judgment on the claim"
],"C.R.S. 10-3-1117(2) and (3): the insurer must disclose the insurer name, each insured, the liability limits, and a copy of the policy within 30 calendar days after a written request sent to its registered agent. A violation costs $100 per day beginning on and including the 31st day, plus attorney fees and costs.");

Cas(2,"Colorado uninsured motorist property damage coverage pays:","The lesser of actual cash value or the cost to repair or replace",[
  "The full replacement cost of a new vehicle of the same model",
  "The unpaid loan balance still owed on the damaged vehicle",
  "Loss of use plus the full repair bill, with no dollar cap"
],"C.R.S. 10-4-610(1): UMPD covers the actual cash value of the vehicle or the cost of repair or replacement, whichever is less. The insurer may apply a deductible. The coverage does not pay when there is no physical contact, when other property insurance pays, or for loss of use.");

Cas(2,"In Colorado, may an insurer reduce UM/UIM benefits by amounts already paid under medical payments coverage or health insurance?","No. UM/UIM cannot be reduced by those payments",[
  "Yes. MedPay is subtracted dollar for dollar",
  "Yes, but only health insurance is subtracted",
  "Only if the UM/UIM limit is under $25,000"
],"C.R.S. 10-4-609(1)(c): UM/UIM coverage is in addition to other coverage and shall not be reduced by a setoff from any other coverage, including legal liability insurance, medical payments coverage, health insurance, or other uninsured or underinsured motorist insurance.");
})();
