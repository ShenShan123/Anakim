* Adapted from Analog Circuits SKY130. analogtobi_1027, core. See docs/blocks.md.
.subckt blk_at_1027 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
Q4 vdd n11 vout1 external_npn
Q5 vdd n10 n11 external_npn
${prefix}6 ib1 ib1 vss vss ${nmos} ${width}
${prefix}7 vout1 ib1 vss vss ${nmos} ${width}
${prefix}8 n10 ib1 vss vss ${nmos} ${width}
${prefix}9 n7 ib1 vss vss ${nmos} ${width}
${prefix}10 n9 vin1 n7 vss ${nmos} ${width}
${prefix}11 n8 vin2 n7 vss ${nmos} ${width}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_1027
