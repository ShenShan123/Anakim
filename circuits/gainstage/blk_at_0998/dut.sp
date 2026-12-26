* Adapted from Analog Circuits SKY130. analogtobi_0998, core. See docs/blocks.md.
.subckt blk_at_0998 vdd vin1 vin2 vout1 vss
${prefix}1 vss n10 n11 vdd ${pmos} ${mir}
${prefix}2 n8 vin1 n7 vdd ${pmos} ${mir}
${prefix}3 n6 vin2 n7 vdd ${pmos} ${mir}
${prefix}4 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n9 vdd vdd ${pmos} ${mir}
Q8 vdd n11 vout1 external_npn
${prefix}9 vout1 n12 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n10 n8 vss vss ${nmos} ${width}
${prefix}12 n8 n6 vss vss ${nmos} ${width}
${prefix}13 n6 n6 vss vss ${nmos} ${width}
C14 vout1 vss 1p
C15 n10 n8 1p
R16 vout1 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_0998
