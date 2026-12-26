* Adapted from Analog Circuits SKY130. analogtobi_1026, core. See docs/blocks.md.
.subckt blk_at_1026 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n8 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 n11 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n10 vss vss ${nmos} ${width}
${prefix}7 n9 n11 vss vss ${nmos} ${width}
${prefix}8 n7 n11 vss vss ${nmos} ${width}
${prefix}9 n8 vss n9 vin1 ${nmos} ${width}
${prefix}10 n8 vss n7 vin2 ${nmos} ${width}
R11 n12 n9 10k
C12 vout1 vss 1p
C13 vout1 n12 1p
Q14 vss n9 n10 external_pnp
Q15 vss n7 n11 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1026
