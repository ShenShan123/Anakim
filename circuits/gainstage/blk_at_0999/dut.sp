* Adapted from Analog Circuits SKY130. analogtobi_0999, core. See docs/blocks.md.
.subckt blk_at_0999 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 ib1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vin1 n8 vdd ${pmos} ${mir}
${prefix}3 n7 vin2 n8 vdd ${pmos} ${mir}
${prefix}4 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n11 vdd vdd ${pmos} ${mir}
Q6 vdd n10 vout1 external_npn
${prefix}7 vout1 n9 vss vss ${nmos} ${width}
${prefix}8 n10 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n7 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
C11 vout1 vss 1p
C12 n10 n9 1p
R13 vout1 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends blk_at_0999
