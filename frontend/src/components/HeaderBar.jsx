import React from 'react';

export default function HeaderBar({ pageTitle, gnbName, lnbName }) {
  return (
    <div className="breadcrumb-bar">
      <div className="page-title">{pageTitle}</div>
      <div className="breadcrumb-path">
        홈
        {[gnbName, lnbName]
          .filter((v, i, arr) => v && arr.indexOf(v) === i)
          .map((v) => (
            <React.Fragment key={v}>
              {' > '}
              {v}
            </React.Fragment>
          ))}
      </div>
    </div>
  );
}
