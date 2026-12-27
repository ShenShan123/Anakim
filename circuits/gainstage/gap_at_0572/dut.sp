* Analog Circuits SKY130, analogtobi_0572. See docs/source-audit.md.
.subckt gap_at_0572 vdd vin1 vin2 vout1 vout2 vss
R1 vdd n10 10k
R2 n9 n10 10k
R3 n6 n10 10k
${prefix}4 n10 n10 vss vss ${nmos} ${width}
${prefix}5 vout1 vin2 n7 vss ${nmos} ${mir}
${prefix}6 vout2 vin1 n7 vss ${nmos} ${mir}
${prefix}7 vout2 vin2 n8 vss ${nmos} ${mir}
${prefix}8 vout1 vin1 n8 vss ${nmos} ${mir}
${prefix}9 n8 n9 vss vss ${nmos} ${mir}
${prefix}10 n7 n6 vss vss ${nmos} ${mir}
C11 vout2 vss 1p
C12 vss vout1 1p
C13 vout2 n9 1p
C14 vout1 n6 1p
L15 vdd wireL15 1u
RL15 wireL15 vout2 1
L16 vdd wireL16 1u
RL16 wireL16 vout1 1
.ends gap_at_0572
