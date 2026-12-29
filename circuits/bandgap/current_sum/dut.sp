* Fractional current-mode reference with a MOS error amplifier and external matched PNPs.
.subckt current_sum out vdd vss
* A resistor-biased NMOS pair senses the two branches. A weak pull-down aids startup.
Rbias vdd biasn 'rbk*1k'
${prefix}1 biasn biasn vss vss ${nmos} ${biasw}
${prefix}2 tail biasn vss vss ${nmos} ${biasw}
${prefix}3 gate e1 tail vss ${nmos} ${biasw}
${prefix}4 copy sense tail vss ${nmos} ${biasw}
${prefix}5 copy copy vdd vdd ${pmos} ${biasw}
${prefix}6 gate copy vdd vdd ${pmos} ${biasw}
Rstart gate vss 10meg
Cgate gate vss 100f
* With equal sense voltages the mirror sums VBE/300k and delta-VBE/Rptat.
${prefix}7 e1 gate vdd vdd ${pmos} ${branch}
${prefix}8 sense gate vdd vdd ${pmos} ${branch}
${prefix}9 out gate vdd vdd ${pmos} ${branch}
Rsmall e1 vss 300k
Rlarge sense vss 300k
Rptat sense e8 '300k/kptat'
Qsmall vss vss e1 external_pnp 1
Qlarge vss vss e8 external_pnp 8
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
Rout out vss 120k
Cout out vss 500f
.ends current_sum
