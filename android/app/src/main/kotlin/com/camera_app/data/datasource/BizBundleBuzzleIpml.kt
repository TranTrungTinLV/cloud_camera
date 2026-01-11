package com.camera_app.data.datasource

import com.thingclips.smart.commonbiz.bizbundle.family.api.AbsBizBundleFamilyService

class BizBundleFamilyServiceImpl : AbsBizBundleFamilyService() {
    private var mHomeId: Long = 0
    private var mHomeName: String? = null

    override fun getCurrentHomeId(): Long = mHomeId

    override fun shiftCurrentFamily(familyId: Long, curName: String) {
        super.shiftCurrentFamily(familyId, curName)
        mHomeId = familyId
        mHomeName = curName
    }
}