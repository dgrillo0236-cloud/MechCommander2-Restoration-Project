//===========================================================================//
// Copyright (C) Microsoft Corporation. All rights reserved.                 //
//===========================================================================//

//----------------------------------------------------------------------------
// Global Fast File Code.
//

#include"heap.h"
#include"fastfile.h"
#include<ctype.h>
#include"platform_str.h"
#include <string>
#include <cstdio>

long ffLastError = 0;

#define NO_ERR		0
//-----------------------------------------------------------------------------------
bool FastFileInit (const char *fname)
{
	if (numFastFiles == maxFastFiles)
	{
		ffLastError = -1;
		return FALSE;
	}

	//-----------------------------------------------------------------------------
	//-- Open this fast file, add it to the list O pointers and return TRUE if OK!
	fastFiles[numFastFiles] = new FastFile;
	long result = fastFiles[numFastFiles]->open(fname);
	if (result != NO_ERR)
	{
		ffLastError = result;
		fprintf(stderr, "[FastFile] Failed opening %s: %ld\n", fname, result);
		delete fastFiles[numFastFiles];
		fastFiles[numFastFiles] = NULL;
		return FALSE;
	}

	fprintf(stderr, "[FastFile] Opened %s: %ld entries\n", fname, fastFiles[numFastFiles]->getNumFiles());
	numFastFiles++;

	return TRUE;
}

//-----------------------------------------------------------------------------------
void FastFileFini (void)
{
	if (fastFiles)
	{
		long currentFastFile = 0;
		while (currentFastFile < maxFastFiles)
		{
			if (fastFiles[currentFastFile])
			{
				fastFiles[currentFastFile]->close();
	
				delete fastFiles[currentFastFile];
				fastFiles[currentFastFile] = NULL;
			}
	
			currentFastFile++;
		}
	}

	free(fastFiles);
	fastFiles = NULL;
	numFastFiles= 0;
}

//-----------------------------------------------------------------------------------
FastFile *FastFileFind (const char *fname, long &fastFileHandle)
{
	if (fastFiles)
	{
		DWORD thisHash = elfHash(fname);
		long currentFastFile = 0;
		long tempHandle = -1;
		while (currentFastFile < numFastFiles)
		{
			tempHandle = fastFiles[currentFastFile]->openFast(thisHash,fname);
			if (tempHandle != -1)
			{
				fastFileHandle = tempHandle;
				return fastFiles[currentFastFile];
			}

			currentFastFile++;
		}

// Retail archives retain Windows separators; converted archives use forward slashes.
        std::string alternate(fname);
        for (char& c : alternate)
            if (c == '/') c = '\\';
            else if (c == '\\') c = '/';
        if (alternate != fname)
        {
            thisHash = elfHash(alternate.c_str());
            for (currentFastFile = 0; currentFastFile < numFastFiles; ++currentFastFile)
            {
                tempHandle = fastFiles[currentFastFile]->openFast(thisHash, alternate.c_str());
                if (tempHandle != -1)
                {
                    fastFileHandle = tempHandle;
                    return fastFiles[currentFastFile];
                }
            }
        }

	}


	return NULL;
}

//------------------------------------------------------------------
DWORD elfHash (const char *name)
{
    unsigned long   h = 0, g;
    while ( *name )
    {
        h = ( h << 4 ) + *name++;
        if ( (g = h & 0xF0000000) )
            h ^= g >> 24;
        h &= ~g;
    }
    return h;
}

//-----------------------------------------------------------------------------------




